import 'package:bloc/bloc.dart';

import '../../../core/utils/api_exception.dart';
import '../../../core/utils/notice.dart';
import '../../../domain/repository/user_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final UserRepository repository;

  DashboardBloc({required this.repository}) : super(const DashboardState()) {
    on<DashboardLoadRequested>(_onLoad);
  }

  Future<void> _onLoad(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.data == null) emit(state.copyWith(status: UsersStatus.loading));
    try {
      final res = await repository.getDashboard();
      emit(
        state.copyWith(
          status: UsersStatus.success,
          data: res.data,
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
}
