/// All API endpoints of the PHP backend (folder: zigma/api/).
///
/// Android emulator  -> http://10.0.2.2/zigma/api/
/// Real phone (Wi-Fi) -> http://<your PC IP>/zigma/api/   (find it with `ipconfig`)
///
/// Change it without editing code:
///   flutter run --dart-define=BASE_URL=http://192.168.1.5/zigma/api/
class AppUrls {
  AppUrls._();

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://172.31.5.28/zigma/api/',
  );
  //static const String baseUrl = "https://rolebased.free.nf/zigma/api/";

  //static const String baseUrl ='http://172.31.5.28/zigma/api/';
  static const String login = 'login.php';
  static const String refresh = 'refresh.php';
  static const String logout = 'logout.php';
  static const String me = 'me.php';
  static const String dashboard = 'dashboard_summary.php';

  static const String employees = 'employees_list.php';
  static const String employeeCreate = 'employee_create.php';
  static const String employeeUpdate = 'employee_update.php';
  static const String employeeDelete = 'employee_delete.php';

  static const String roles = 'roles_list.php';
  static const String roleSave = 'role_save.php';
  static const String roleDelete = 'role_delete.php';
  static const String permissions = 'permissions_list.php';
  static const String rolePermissionsGet = 'role_permissions_get.php';
  static const String rolePermissionsSave = 'role_permissions_save.php';

  static const String tasks = 'tasks_list.php';
  static const String taskCreate = 'task_create.php';
  static const String taskStatus = 'task_status.php';
  static const String taskDelete = 'task_delete.php';

  static const String leaves = 'leave_list.php';
  static const String leaveApply = 'leave_apply.php';
  static const String leaveReview = 'leave_review.php';

  static const String activity = 'activity_list.php';
  static const String report = 'report_summary.php';
}
