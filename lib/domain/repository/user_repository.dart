import '../../data/model/auth_model.dart';
import '../../data/model/employee_model.dart';
import '../../data/model/leave_model.dart';
import '../../data/model/report_model.dart';
import '../../data/model/role_model.dart';
import '../../data/model/task_model.dart';

/// Data + a flag that says "this came from the phone database (offline)".
class Cached<T> {
  final T data;
  final bool fromCache;

  const Cached(this.data, {this.fromCache = false});
}

class SyncResult {
  final int synced;
  final int failed;

  const SyncResult({this.synced = 0, this.failed = 0});
}

abstract class UserRepository {
  // ---- account
  AuthSession? get session;
  Future<AuthSession> login(String loginId, String password);
  Future<AuthSession?> restoreSession();
  Future<AuthSession?> refreshProfile();
  Future<void> logout();
  Future<void> clearSession();

  // ---- dashboard
  Future<Cached<DashboardModel>> getDashboard();

  // ---- tasks
  Future<Cached<List<TaskModel>>> getTasks();
  Future<void> createTask(Map<String, dynamic> params);

  /// returns true when the change was saved offline (queued)
  Future<bool> updateTaskStatus(int id, String status);
  Future<void> deleteTask(int id);

  // ---- leave
  Future<Cached<List<LeaveModel>>> getLeaves();

  /// returns true when the request was saved offline (queued)
  Future<bool> applyLeave(Map<String, dynamic> params);
  Future<void> reviewLeave(int id, String action, String note);

  // ---- employees
  Future<Cached<List<EmployeeModel>>> getEmployees();
  Future<void> createEmployee(Map<String, dynamic> params);
  Future<void> updateEmployee(Map<String, dynamic> params);
  Future<void> deleteEmployee(int id);

  // ---- roles and permissions
  Future<Cached<List<RoleModel>>> getRoles();
  Future<void> saveRole(Map<String, dynamic> params);
  Future<void> deleteRole(int id);
  Future<Cached<List<PermissionModel>>> getPermissions();
  Future<Cached<List<int>>> getRolePermissionIds(int roleId);
  Future<void> saveRolePermissions(int roleId, List<int> ids);

  // ---- reports and activity
  Future<Cached<ReportModel>> getReport();
  Future<Cached<List<ActivityModel>>> getActivity();

  // ---- offline queue
  Future<SyncResult> syncPending();
}
