import 'package:bloc/bloc.dart';

import '../../../core/utils/api_exception.dart';
import '../../../core/utils/notice.dart';
import '../../../domain/repository/user_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final UserRepository repository;

  TaskBloc({required this.repository}) : super(const TaskState()) {
    on<TaskLoadRequested>(_onLoad);
    on<TaskCreateRequested>(_onCreate);
    on<TaskStatusChanged>(_onStatusChanged);
    on<TaskDeleteRequested>(_onDelete);
  }

  Future<void> _onLoad(TaskLoadRequested event, Emitter<TaskState> emit) async {
    if (!event.silent && state.tasks.isEmpty) {
      emit(state.copyWith(status: UsersStatus.loading));
    }
    try {
      final res = await repository.getTasks();
      emit(
        state.copyWith(
          status: UsersStatus.success,
          tasks: res.data,
          fromCache: res.fromCache,
          loadedAt: DateTime.now().microsecondsSinceEpoch,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: UsersStatus.error,
          errorMessage: errorText(e),
          loadedAt: DateTime.now().microsecondsSinceEpoch,
        ),
      );
    }
  }

  Future<void> _onCreate(
    TaskCreateRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(saving: true, fieldErrors: const {}));
    try {
      await repository.createTask(event.params);
      emit(
        state.copyWith(
          saving: false,
          notice: Notice('Task assigned successfully'),
        ),
      );
      add(const TaskLoadRequested(silent: true));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          saving: false,
          fieldErrors: e.errors,
          notice: Notice(e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          saving: false,
          notice: Notice(errorText(e), isError: true),
        ),
      );
    }
  }

  Future<void> _onStatusChanged(
    TaskStatusChanged event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final queued = await repository.updateTaskStatus(event.id, event.status);
      final updated = state.tasks
          .map(
            (t) => t.id == event.id
                ? t.copyWith(status: event.status, queued: queued)
                : t,
          )
          .toList();
      emit(
        state.copyWith(
          tasks: updated,
          notice: Notice(
            queued
                ? 'No internet. Saved on the phone, it will sync later'
                : 'Task status updated',
          ),
        ),
      );
    } catch (e) {
      emit(state.copyWith(notice: Notice(errorText(e), isError: true)));
    }
  }

  Future<void> _onDelete(
    TaskDeleteRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await repository.deleteTask(event.id);
      emit(
        state.copyWith(
          tasks: state.tasks.where((t) => t.id != event.id).toList(),
          notice: Notice('Task deleted successfully'),
        ),
      );
    } catch (e) {
      emit(state.copyWith(notice: Notice(errorText(e), isError: true)));
    }
  }
}
