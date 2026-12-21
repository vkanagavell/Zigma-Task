/// Permission codes. They come from the database (role_permissions table).
/// The app never checks a ROLE NAME, only these codes, so a Super Admin can
/// create a new role and tick permissions and the app adapts by itself.
class Perm {
  Perm._();

  static const dashboardView = 'dashboard.view';

  static const employeeViewAll = 'employee.view_all';
  static const employeeViewTeam = 'employee.view_team';
  static const employeeCreate = 'employee.create';
  static const employeeUpdate = 'employee.update';
  static const employeeDelete = 'employee.delete';
  static const employeeSetRole = 'employee.set_role';

  static const roleView = 'role.view';
  static const roleManage = 'role.manage';

  static const taskViewOwn = 'task.view_own';
  static const taskViewTeam = 'task.view_team';
  static const taskViewAll = 'task.view_all';
  static const taskAssign = 'task.assign';
  static const taskUpdateStatus = 'task.update_status';
  static const taskDelete = 'task.delete';

  static const leaveApply = 'leave.apply';
  static const leaveViewOwn = 'leave.view_own';
  static const leaveViewTeam = 'leave.view_team';
  static const leaveViewAll = 'leave.view_all';
  static const leaveApprove = 'leave.approve';

  static const activityViewTeam = 'activity.view_team';
  static const activityViewAll = 'activity.view_all';

  static const reportView = 'report.view';

  static const taskView = [taskViewOwn, taskViewTeam, taskViewAll];
  static const leaveView = [leaveViewOwn, leaveViewTeam, leaveViewAll];
  static const employeeView = [employeeViewAll, employeeViewTeam];
  static const activityView = [activityViewTeam, activityViewAll];
}
