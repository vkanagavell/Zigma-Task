import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';

class LeaveModel extends Equatable {
  final int id;
  final int userId;
  final String userName;
  final String leaveType;
  final String startDate;
  final String endDate;
  final int days;
  final String reason;
  final String status;
  final String? reviewedByName;
  final String? reviewNote;
  final String? createdAt;

  /// true = applied offline, waiting to be sent to the server
  final bool queued;

  const LeaveModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.days,
    this.reason = '',
    required this.status,
    this.reviewedByName,
    this.reviewNote,
    this.createdAt,
    this.queued = false,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> j) => LeaveModel(
    id: toInt(j['id']),
    userId: toInt(j['user_id']),
    userName: (j['user_name'] ?? '').toString(),
    leaveType: (j['leave_type'] ?? 'casual').toString(),
    startDate: (j['start_date'] ?? '').toString(),
    endDate: (j['end_date'] ?? '').toString(),
    days: toInt(j['days'], 1),
    reason: (j['reason'] ?? '').toString(),
    status: (j['status'] ?? 'pending').toString(),
    reviewedByName: toStr(j['reviewed_by_name']),
    reviewNote: toStr(j['review_note']),
    createdAt: toStr(j['created_at']),
  );

  /// A leave request saved offline (negative id = not on the server yet).
  factory LeaveModel.queuedFrom({
    required int pendingId,
    required Map<String, dynamic> payload,
    required int userId,
    required String userName,
  }) {
    final start = (payload['start_date'] ?? '').toString();
    final end = (payload['end_date'] ?? '').toString();
    final s = DateTime.tryParse(start);
    final e = DateTime.tryParse(end);
    final days = (s != null && e != null) ? e.difference(s).inDays + 1 : 1;
    return LeaveModel(
      id: -pendingId,
      userId: userId,
      userName: userName,
      leaveType: (payload['leave_type'] ?? 'casual').toString(),
      startDate: start,
      endDate: end,
      days: days,
      reason: (payload['reason'] ?? '').toString(),
      status: 'pending',
      queued: true,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    userName,
    leaveType,
    startDate,
    endDate,
    days,
    reason,
    status,
    reviewedByName,
    reviewNote,
    createdAt,
    queued,
  ];
}
