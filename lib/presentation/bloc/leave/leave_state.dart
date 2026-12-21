import 'package:equatable/equatable.dart';

import '../../../core/utils/notice.dart';
import '../../../data/model/leave_model.dart';

class LeaveState extends Equatable {
  final UsersStatus status;
  final List<LeaveModel> leaves;
  final bool fromCache;
  final bool saving;
  final Map<String, String> fieldErrors;
  final Notice? notice;
  final String? errorMessage;
  final int loadedAt;

  const LeaveState({
    this.status = UsersStatus.initial,
    this.leaves = const [],
    this.fromCache = false,
    this.saving = false,
    this.fieldErrors = const {},
    this.notice,
    this.errorMessage,
    this.loadedAt = 0,
  });

  LeaveState copyWith({
    UsersStatus? status,
    List<LeaveModel>? leaves,
    bool? fromCache,
    bool? saving,
    Map<String, String>? fieldErrors,
    Notice? notice,
    String? errorMessage,
    int? loadedAt,
  }) {
    return LeaveState(
      status: status ?? this.status,
      leaves: leaves ?? this.leaves,
      fromCache: fromCache ?? this.fromCache,
      saving: saving ?? this.saving,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      notice: notice ?? this.notice,
      errorMessage: errorMessage ?? this.errorMessage,
      loadedAt: loadedAt ?? this.loadedAt,
    );
  }

  @override
  List<Object?> get props => [
    status,
    leaves,
    fromCache,
    saving,
    fieldErrors,
    notice,
    errorMessage,
    loadedAt,
  ];
}
