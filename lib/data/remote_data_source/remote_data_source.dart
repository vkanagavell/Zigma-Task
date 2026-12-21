import '../../core/constants/app_constants.dart';
import '../../core/network/dio_client.dart';

/// Talks to the PHP API. It returns raw JSON (maps / lists) like the
/// reference RemoteDataSource. The repository turns them into models.
abstract class RemoteDataSource {
  Future<Map<String, dynamic>> login(String loginId, String password);
  Future<void> logout(String refreshToken);
  Future<Map<String, dynamic>> me();

  Future<Map<String, dynamic>> dashboard();

  Future<List<Map<String, dynamic>>> tasks();
  Future<void> createTask(Map<String, dynamic> params);
  Future<void> updateTaskStatus(int id, String status);
  Future<void> deleteTask(int id);

  Future<List<Map<String, dynamic>>> leaves();
  Future<void> applyLeave(Map<String, dynamic> params);
  Future<void> reviewLeave(int id, String action, String note);

  Future<List<Map<String, dynamic>>> employees();
  Future<void> createEmployee(Map<String, dynamic> params);
  Future<void> updateEmployee(Map<String, dynamic> params);
  Future<void> deleteEmployee(int id);

  Future<List<Map<String, dynamic>>> roles();
  Future<void> saveRole(Map<String, dynamic> params);
  Future<void> deleteRole(int id);
  Future<List<Map<String, dynamic>>> permissions();
  Future<List<Map<String, dynamic>>> rolePermissions(int roleId);
  Future<void> saveRolePermissions(int roleId, List<int> ids);

  Future<Map<String, dynamic>> report();
  Future<List<Map<String, dynamic>>> activity({int limit = 100});
}

class RemoteDataSourceImpl implements RemoteDataSource {
  final DioApiClient dioApiClient;

  RemoteDataSourceImpl(this.dioApiClient);

  List<Map<String, dynamic>> _rows(Map<String, dynamic> body) =>
      ((body['data'] ?? []) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

  // ---------------- account
  @override
  Future<Map<String, dynamic>> login(String loginId, String password) =>
      dioApiClient.createData(AppUrls.login, {
        'login_id': loginId,
        'password': password,
      }, public: true);

  @override
  Future<void> logout(String refreshToken) async {
    await dioApiClient.createData(AppUrls.logout, {
      'refresh_token': refreshToken,
    }, public: true);
  }

  @override
  Future<Map<String, dynamic>> me() => dioApiClient.readData(AppUrls.me);

  // ---------------- dashboard
  @override
  Future<Map<String, dynamic>> dashboard() async {
    final body = await dioApiClient.readData(AppUrls.dashboard);
    return Map<String, dynamic>.from(body['data'] as Map);
  }

  // ---------------- tasks
  @override
  Future<List<Map<String, dynamic>>> tasks() async =>
      _rows(await dioApiClient.readData(AppUrls.tasks));

  @override
  Future<void> createTask(Map<String, dynamic> params) async {
    await dioApiClient.createData(AppUrls.taskCreate, params);
  }

  @override
  Future<void> updateTaskStatus(int id, String status) async {
    await dioApiClient.createData(AppUrls.taskStatus, {
      'id': id,
      'status': status,
    });
  }

  @override
  Future<void> deleteTask(int id) async {
    await dioApiClient.createData(AppUrls.taskDelete, {'id': id});
  }

  // ---------------- leave
  @override
  Future<List<Map<String, dynamic>>> leaves() async =>
      _rows(await dioApiClient.readData(AppUrls.leaves));

  @override
  Future<void> applyLeave(Map<String, dynamic> params) async {
    await dioApiClient.createData(AppUrls.leaveApply, params);
  }

  @override
  Future<void> reviewLeave(int id, String action, String note) async {
    await dioApiClient.createData(AppUrls.leaveReview, {
      'id': id,
      'action': action,
      'note': note,
    });
  }

  // ---------------- employees
  @override
  Future<List<Map<String, dynamic>>> employees() async =>
      _rows(await dioApiClient.readData(AppUrls.employees));

  @override
  Future<void> createEmployee(Map<String, dynamic> params) async {
    await dioApiClient.createData(AppUrls.employeeCreate, params);
  }

  @override
  Future<void> updateEmployee(Map<String, dynamic> params) async {
    await dioApiClient.createData(AppUrls.employeeUpdate, params);
  }

  @override
  Future<void> deleteEmployee(int id) async {
    await dioApiClient.createData(AppUrls.employeeDelete, {'id': id});
  }

  // ---------------- roles
  @override
  Future<List<Map<String, dynamic>>> roles() async =>
      _rows(await dioApiClient.readData(AppUrls.roles));

  @override
  Future<void> saveRole(Map<String, dynamic> params) async {
    await dioApiClient.createData(AppUrls.roleSave, params);
  }

  @override
  Future<void> deleteRole(int id) async {
    await dioApiClient.createData(AppUrls.roleDelete, {'id': id});
  }

  @override
  Future<List<Map<String, dynamic>>> permissions() async =>
      _rows(await dioApiClient.readData(AppUrls.permissions));

  @override
  Future<List<Map<String, dynamic>>> rolePermissions(int roleId) async => _rows(
    await dioApiClient.readData(
      AppUrls.rolePermissionsGet,
      query: {'role_id': roleId},
    ),
  );

  @override
  Future<void> saveRolePermissions(int roleId, List<int> ids) async {
    await dioApiClient.createData(AppUrls.rolePermissionsSave, {
      'role_id': roleId,
      'permission_ids': ids.join(','),
    });
  }

  // ---------------- reports
  @override
  Future<Map<String, dynamic>> report() async {
    final body = await dioApiClient.readData(AppUrls.report);
    return Map<String, dynamic>.from(body['data'] as Map);
  }

  @override
  Future<List<Map<String, dynamic>>> activity({int limit = 100}) async => _rows(
    await dioApiClient.readData(AppUrls.activity, query: {'limit': limit}),
  );
}
