import 'package:equatable/equatable.dart';

import '../../../core/utils/notice.dart';
import '../../../data/model/report_model.dart';

class ReportState extends Equatable {
  final UsersStatus status;
  final ReportModel? report;
  final String? errorMessage;

  final UsersStatus activityStatus;
  final List<ActivityModel> activities;
  final String? activityError;

  final bool fromCache;
  final int loadedAt;

  const ReportState({
    this.status = UsersStatus.initial,
    this.report,
    this.errorMessage,
    this.activityStatus = UsersStatus.initial,
    this.activities = const [],
    this.activityError,
    this.fromCache = false,
    this.loadedAt = 0,
  });

  ReportState copyWith({
    UsersStatus? status,
    ReportModel? report,
    String? errorMessage,
    UsersStatus? activityStatus,
    List<ActivityModel>? activities,
    String? activityError,
    bool? fromCache,
    int? loadedAt,
  }) {
    return ReportState(
      status: status ?? this.status,
      report: report ?? this.report,
      errorMessage: errorMessage ?? this.errorMessage,
      activityStatus: activityStatus ?? this.activityStatus,
      activities: activities ?? this.activities,
      activityError: activityError ?? this.activityError,
      fromCache: fromCache ?? this.fromCache,
      loadedAt: loadedAt ?? this.loadedAt,
    );
  }

  @override
  List<Object?> get props => [
    status,
    report,
    errorMessage,
    activityStatus,
    activities,
    activityError,
    fromCache,
    loadedAt,
  ];
}
