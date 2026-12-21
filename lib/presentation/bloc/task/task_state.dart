import 'package:equatable/equatable.dart';

import '../../../core/utils/notice.dart';
import '../../../data/model/task_model.dart';

class TaskState extends Equatable {
  final UsersStatus status;
  final List<TaskModel> tasks;
  final bool fromCache;
  final bool saving;
  final Map<String, String> fieldErrors;
  final Notice? notice;
  final String? errorMessage;
  final int loadedAt;

  const TaskState({
    this.status = UsersStatus.initial,
    this.tasks = const [],
    this.fromCache = false,
    this.saving = false,
    this.fieldErrors = const {},
    this.notice,
    this.errorMessage,
    this.loadedAt = 0,
  });

  TaskState copyWith({
    UsersStatus? status,
    List<TaskModel>? tasks,
    bool? fromCache,
    bool? saving,
    Map<String, String>? fieldErrors,
    Notice? notice,
    String? errorMessage,
    int? loadedAt,
  }) {
    return TaskState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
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
    tasks,
    fromCache,
    saving,
    fieldErrors,
    notice,
    errorMessage,
    loadedAt,
  ];
}
