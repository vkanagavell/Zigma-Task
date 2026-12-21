import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';
import 'task_model.dart';

class DashboardModel extends Equatable {
  final Map<String, int> myTasks;
  final Map<String, int> myLeaves;
  final List<TaskModel> recentTasks;
  final int? teamSize;
  final Map<String, int>? teamTasks;
  final int? pendingApprovals;

  const DashboardModel({
    required this.myTasks,
    required this.myLeaves,
    required this.recentTasks,
    this.teamSize,
    this.teamTasks,
    this.pendingApprovals,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> j) => DashboardModel(
    myTasks: countMap(j['my_tasks']),
    myLeaves: countMap(j['my_leaves']),
    recentTasks: toList(j['recent_tasks'], TaskModel.fromJson),
    teamSize: toIntOrNull(j['team_size']),
    teamTasks: j['team_tasks'] == null ? null : countMap(j['team_tasks']),
    pendingApprovals: toIntOrNull(j['pending_approvals']),
  );

  @override
  List<Object?> get props => [
    myTasks,
    myLeaves,
    recentTasks,
    teamSize,
    teamTasks,
    pendingApprovals,
  ];
}

class ReportModel extends Equatable {
  final Map<String, int> employees;
  final Map<String, int> employeesPerRole;
  final Map<String, int> tasksByStatus;
  final Map<String, int> tasksByPriority;
  final int tasksOverdue;
  final Map<String, int> leavesByStatus;

  const ReportModel({
    required this.employees,
    required this.employeesPerRole,
    required this.tasksByStatus,
    required this.tasksByPriority,
    required this.tasksOverdue,
    required this.leavesByStatus,
  });

  factory ReportModel.fromJson(Map<String, dynamic> j) {
    final perRole = <String, int>{};
    if (j['employees_per_role'] is List) {
      for (final r in (j['employees_per_role'] as List)) {
        perRole['${r['role']}'] = toInt(r['total']);
      }
    }
    return ReportModel(
      employees: countMap(j['employees']),
      employeesPerRole: perRole,
      tasksByStatus: countMap(j['tasks_by_status']),
      tasksByPriority: countMap(j['tasks_by_priority']),
      tasksOverdue: toInt(j['tasks_overdue']),
      leavesByStatus: countMap(j['leaves_by_status']),
    );
  }

  @override
  List<Object?> get props => [
    employees,
    employeesPerRole,
    tasksByStatus,
    tasksByPriority,
    tasksOverdue,
    leavesByStatus,
  ];
}

class ActivityModel extends Equatable {
  final int id;
  final String userName;
  final String action;
  final String entity;
  final String details;
  final String createdAt;

  const ActivityModel({
    required this.id,
    required this.userName,
    required this.action,
    this.entity = '',
    this.details = '',
    this.createdAt = '',
  });

  factory ActivityModel.fromJson(Map<String, dynamic> j) => ActivityModel(
    id: toInt(j['id']),
    userName: (j['user_name'] ?? 'System').toString(),
    action: (j['action'] ?? '').toString(),
    entity: (j['entity'] ?? '').toString(),
    details: (j['details'] ?? '').toString(),
    createdAt: (j['created_at'] ?? '').toString(),
  );

  @override
  List<Object?> get props => [id, userName, action, entity, details, createdAt];
}
