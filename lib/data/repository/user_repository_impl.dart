import 'package:uuid/uuid.dart';

import '../../core/storage/token_storage.dart';
import '../../core/utils/api_exception.dart';
import '../../core/utils/json_utils.dart';
import '../../domain/repository/user_repository.dart';
import '../local_data_source/local_data_source.dart';
import '../model/auth_model.dart';
import '../model/employee_model.dart';
import '../model/leave_model.dart';
import '../model/report_model.dart';
import '../model/role_model.dart';
import '../model/task_model.dart';
import '../remote_data_source/remote_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  final RemoteDataSource remote;
  final LocalDataSource local;
  final TokenStorage tokens;

  UserRepositoryImpl({
    required this.remote,
    required this.local,
    required this.tokens,
  });

  AuthSession? _session;
  bool _syncing = false;

  @override
  AuthSession? get session => _session;

  int get _uid => _session?.user.id ?? 0;

  String _key(String name) => 'u$_uid:$name';

  /// Online first. When the phone has no connection, the last saved answer
  /// from SQFlite is returned (fromCache = true).
  Future<Cached<T>> _cached<T>(
    String name,
    Future<dynamic> Function() fetch,
    T Function(dynamic raw) parse,
  ) async {
    final key = _key(name);
    try {
      final raw = await fetch();
      await local.putJson(key, raw);
      return Cached<T>(parse(raw));
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      final saved = await local.getJson(key);
      if (saved == null) rethrow;
      return Cached<T>(parse(saved), fromCache: true);
    }
  }

  // ====================================================== account
  @override
  Future<AuthSession> login(String loginId, String password) async {
    final body = await remote.login(loginId, password);
    final access = body['access_token'];
    final refresh = body['refresh_token'];
    if (access is! String || refresh is! String) {
      throw const ApiException('Login failed. No token received');
    }
    await tokens.save(access, refresh);

    var session = AuthSession.fromJson(body);
    _session = session;
    try {
      // me.php has the full profile (email, phone, department, manager)
      session = AuthSession.fromJson(await remote.me());
      _session = session;
    } catch (_) {}
    await local.putJson('session', session.toJson());
    return session;
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final refresh = await tokens.refreshToken;
    if (refresh == null) return null;

    final saved = await local.getJson('session');
    if (saved is Map) {
      _session = AuthSession.fromJson(toMap(saved));
      return _session;
    }
    try {
      final s = AuthSession.fromJson(await remote.me());
      _session = s;
      await local.putJson('session', s.toJson());
      return s;
    } catch (_) {
      return null;
    }
  }

  /// Asks the server again who I am. This is how a changed role/permission
  /// reaches the phone. Returns null when offline.
  @override
  Future<AuthSession?> refreshProfile() async {
    try {
      final s = AuthSession.fromJson(await remote.me());
      _session = s;
      await local.putJson('session', s.toJson());
      return s;
    } on ApiException catch (e) {
      if (e.isNetwork) return null;
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    final refresh = await tokens.refreshToken;
    try {
      if (refresh != null) await remote.logout(refresh);
    } catch (_) {}
    await clearSession();
  }

  @override
  Future<void> clearSession() async {
    await tokens.clear();
    await local.clearCache();
    _session = null;
  }

  // ====================================================== dashboard
  @override
  Future<Cached<DashboardModel>> getDashboard() => _cached(
    'dashboard',
    remote.dashboard,
    (raw) => DashboardModel.fromJson(toMap(raw)),
  );

  // ====================================================== tasks
  @override
  Future<Cached<List<TaskModel>>> getTasks() async {
    final res = await _cached<List<TaskModel>>(
      'tasks',
      remote.tasks,
      (raw) => toList(raw, TaskModel.fromJson),
    );
    // show status changes that are still waiting to be sent
    final waiting = await local.pending(_uid, type: 'task_status');
    if (waiting.isEmpty) return res;

    final changes = <int, String>{
      for (final a in waiting) toInt(a.payload['id']): '${a.payload['status']}',
    };
    final merged = res.data
        .map(
          (t) => changes.containsKey(t.id)
              ? t.copyWith(status: changes[t.id], queued: true)
              : t,
        )
        .toList();
    return Cached(merged, fromCache: res.fromCache);
  }

  @override
  Future<void> createTask(Map<String, dynamic> params) =>
      remote.createTask(params);

  @override
  Future<bool> updateTaskStatus(int id, String status) async {
    try {
      await remote.updateTaskStatus(id, status);
      return false;
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      for (final old in await local.pending(_uid, type: 'task_status')) {
        if (toInt(old.payload['id']) == id) await local.removePending(old.id);
      }
      await local.addPending(_uid, 'task_status', {'id': id, 'status': status});
      return true;
    }
  }

  @override
  Future<void> deleteTask(int id) => remote.deleteTask(id);

  // ====================================================== leave
  @override
  Future<Cached<List<LeaveModel>>> getLeaves() async {
    final res = await _cached<List<LeaveModel>>(
      'leaves',
      remote.leaves,
      (raw) => toList(raw, LeaveModel.fromJson),
    );
    final waiting = await local.pending(_uid, type: 'leave_apply');
    if (waiting.isEmpty) return res;

    final user = _session?.user;
    final queued = waiting
        .map(
          (a) => LeaveModel.queuedFrom(
            pendingId: a.id,
            payload: a.payload,
            userId: _uid,
            userName: user?.name ?? 'Me',
          ),
        )
        .toList()
        .reversed
        .toList();
    return Cached([...queued, ...res.data], fromCache: res.fromCache);
  }

  @override
  Future<bool> applyLeave(Map<String, dynamic> params) async {
    // client_uuid makes the request safe to send twice (the server ignores a repeat)
    final payload = {...params, 'client_uuid': const Uuid().v4()};
    try {
      await remote.applyLeave(payload);
      return false;
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      await local.addPending(_uid, 'leave_apply', payload);
      return true;
    }
  }

  @override
  Future<void> reviewLeave(int id, String action, String note) =>
      remote.reviewLeave(id, action, note);

  // ====================================================== employees
  @override
  Future<Cached<List<EmployeeModel>>> getEmployees() => _cached(
    'employees',
    remote.employees,
    (raw) => toList(raw, EmployeeModel.fromJson),
  );

  @override
  Future<void> createEmployee(Map<String, dynamic> params) =>
      remote.createEmployee(params);

  @override
  Future<void> updateEmployee(Map<String, dynamic> params) =>
      remote.updateEmployee(params);

  @override
  Future<void> deleteEmployee(int id) => remote.deleteEmployee(id);

  // ====================================================== roles
  @override
  Future<Cached<List<RoleModel>>> getRoles() =>
      _cached('roles', remote.roles, (raw) => toList(raw, RoleModel.fromJson));

  @override
  Future<void> saveRole(Map<String, dynamic> params) => remote.saveRole(params);

  @override
  Future<void> deleteRole(int id) => remote.deleteRole(id);

  @override
  Future<Cached<List<PermissionModel>>> getPermissions() => _cached(
    'permissions',
    remote.permissions,
    (raw) => toList(raw, PermissionModel.fromJson),
  );

  @override
  Future<Cached<List<int>>> getRolePermissionIds(int roleId) => _cached(
    'role_permissions_$roleId',
    () => remote.rolePermissions(roleId),
    (raw) => toList<int>(raw, (m) => toInt(m['id'])),
  );

  @override
  Future<void> saveRolePermissions(int roleId, List<int> ids) =>
      remote.saveRolePermissions(roleId, ids);

  // ====================================================== reports
  @override
  Future<Cached<ReportModel>> getReport() => _cached(
    'report',
    remote.report,
    (raw) => ReportModel.fromJson(toMap(raw)),
  );

  @override
  Future<Cached<List<ActivityModel>>> getActivity() => _cached(
    'activity',
    remote.activity,
    (raw) => toList(raw, ActivityModel.fromJson),
  );

  // ====================================================== offline queue
  @override
  Future<SyncResult> syncPending() async {
    if (_session == null || _syncing) return const SyncResult();
    _syncing = true;
    var synced = 0;
    var failed = 0;
    try {
      for (final a in await local.pending(_uid)) {
        try {
          if (a.type == 'leave_apply') {
            await remote.applyLeave(a.payload);
          } else if (a.type == 'task_status') {
            await remote.updateTaskStatus(
              toInt(a.payload['id']),
              '${a.payload['status']}',
            );
          }
          await local.removePending(a.id);
          synced++;
        } on ApiException catch (e) {
          if (e.isNetwork) break; // still offline, try again later
          // the server refused it (for example the date is now in the past)
          await local.removePending(a.id);
          failed++;
        }
      }
    } finally {
      _syncing = false;
    }
    return SyncResult(synced: synced, failed: failed);
  }
}
