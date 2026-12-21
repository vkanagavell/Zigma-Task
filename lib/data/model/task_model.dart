import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';

class TaskModel extends Equatable {
  final int id;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String? dueDate;
  final int assignedTo;
  final String? assignedToName;
  final int? assignedBy;
  final String? assignedByName;
  final String? createdAt;

  /// true while a status change is saved on the phone and not yet on the server
  final bool queued;

  const TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.status,
    this.priority = 'medium',
    this.dueDate,
    this.assignedTo = 0,
    this.assignedToName,
    this.assignedBy,
    this.assignedByName,
    this.createdAt,
    this.queued = false,
  });

  factory TaskModel.fromJson(Map<String, dynamic> j) => TaskModel(
    id: toInt(j['id']),
    title: (j['title'] ?? '').toString(),
    description: (j['description'] ?? '').toString(),
    status: (j['status'] ?? 'pending').toString(),
    priority: (j['priority'] ?? 'medium').toString(),
    dueDate: toStr(j['due_date']),
    assignedTo: toInt(j['assigned_to']),
    assignedToName: toStr(j['assigned_to_name']),
    assignedBy: toIntOrNull(j['assigned_by']),
    assignedByName: toStr(j['assigned_by_name']),
    createdAt: toStr(j['created_at']),
  );

  TaskModel copyWith({String? status, bool? queued}) => TaskModel(
    id: id,
    title: title,
    description: description,
    status: status ?? this.status,
    priority: priority,
    dueDate: dueDate,
    assignedTo: assignedTo,
    assignedToName: assignedToName,
    assignedBy: assignedBy,
    assignedByName: assignedByName,
    createdAt: createdAt,
    queued: queued ?? this.queued,
  );

  bool get isOverdue {
    if (dueDate == null || status == 'completed') return false;
    final d = DateTime.tryParse(dueDate!);
    if (d == null) return false;
    final now = DateTime.now();
    return d.isBefore(DateTime(now.year, now.month, now.day));
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    status,
    priority,
    dueDate,
    assignedTo,
    assignedToName,
    assignedBy,
    assignedByName,
    createdAt,
    queued,
  ];
}
