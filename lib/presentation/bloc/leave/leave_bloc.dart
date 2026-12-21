import 'package:bloc/bloc.dart';

import '../../../core/utils/api_exception.dart';
import '../../../core/utils/notice.dart';
import '../../../domain/repository/user_repository.dart';
import 'leave_event.dart';
import 'leave_state.dart';

class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  final UserRepository repository;

  LeaveBloc({required this.repository}) : super(const LeaveState()) {
    on<LeaveLoadRequested>(_onLoad);
    on<LeaveApplyRequested>(_onApply);
    on<LeaveReviewRequested>(_onReview);
  }

  Future<void> _onLoad(
    LeaveLoadRequested event,
    Emitter<LeaveState> emit,
  ) async {
    if (!event.silent && state.leaves.isEmpty) {
      emit(state.copyWith(status: UsersStatus.loading));
    }
    try {
      final res = await repository.getLeaves();
      emit(
        state.copyWith(
          status: UsersStatus.success,
          leaves: res.data,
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

  Future<void> _onApply(
    LeaveApplyRequested event,
    Emitter<LeaveState> emit,
  ) async {
    emit(state.copyWith(saving: true, fieldErrors: const {}));
    try {
      final queued = await repository.applyLeave(event.params);
      emit(
        state.copyWith(
          saving: false,
          notice: Notice(
            queued
                ? 'No internet. Leave saved on the phone, it will be sent later'
                : 'Leave request submitted',
          ),
        ),
      );
      add(const LeaveLoadRequested(silent: true));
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

  Future<void> _onReview(
    LeaveReviewRequested event,
    Emitter<LeaveState> emit,
  ) async {
    try {
      await repository.reviewLeave(event.id, event.action, event.note);
      emit(
        state.copyWith(
          notice: Notice(
            event.action == 'approve'
                ? 'Leave request approved'
                : 'Leave request rejected',
          ),
        ),
      );
      add(const LeaveLoadRequested(silent: true));
    } catch (e) {
      emit(state.copyWith(notice: Notice(errorText(e), isError: true)));
    }
  }
}
