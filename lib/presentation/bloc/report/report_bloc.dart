import 'package:bloc/bloc.dart';

import '../../../core/utils/api_exception.dart';
import '../../../core/utils/notice.dart';
import '../../../domain/repository/user_repository.dart';
import 'report_event.dart';
import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final UserRepository repository;

  ReportBloc({required this.repository}) : super(const ReportState()) {
    on<ReportLoadRequested>(_onReport);
    on<ActivityLoadRequested>(_onActivity);
  }

  Future<void> _onReport(
    ReportLoadRequested event,
    Emitter<ReportState> emit,
  ) async {
    if (state.report == null) emit(state.copyWith(status: UsersStatus.loading));
    try {
      final res = await repository.getReport();
      emit(
        state.copyWith(
          status: UsersStatus.success,
          report: res.data,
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

  Future<void> _onActivity(
    ActivityLoadRequested event,
    Emitter<ReportState> emit,
  ) async {
    if (state.activities.isEmpty) {
      emit(state.copyWith(activityStatus: UsersStatus.loading));
    }
    try {
      final res = await repository.getActivity();
      emit(
        state.copyWith(
          activityStatus: UsersStatus.success,
          activities: res.data,
          fromCache: res.fromCache,
          loadedAt: DateTime.now().microsecondsSinceEpoch,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          activityStatus: UsersStatus.error,
          activityError: errorText(e),
          loadedAt: DateTime.now().microsecondsSinceEpoch,
        ),
      );
    }
  }
}
