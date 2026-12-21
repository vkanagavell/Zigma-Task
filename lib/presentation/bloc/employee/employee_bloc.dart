import 'package:bloc/bloc.dart';

import '../../../core/utils/api_exception.dart';
import '../../../core/utils/notice.dart';
import '../../../domain/repository/user_repository.dart';
import 'employee_event.dart';
import 'employee_state.dart';

class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  final UserRepository repository;

  EmployeeBloc({required this.repository}) : super(const EmployeeState()) {
    on<EmployeeLoadRequested>(_onLoad);
    on<EmployeeCreateRequested>(_onCreate);
    on<EmployeeUpdateRequested>(_onUpdate);
    on<EmployeeDeleteRequested>(_onDelete);
  }

  Future<void> _onLoad(
    EmployeeLoadRequested event,
    Emitter<EmployeeState> emit,
  ) async {
    if (!event.silent && state.employees.isEmpty) {
      emit(state.copyWith(status: UsersStatus.loading));
    }
    try {
      final res = await repository.getEmployees();
      emit(
        state.copyWith(
          status: UsersStatus.success,
          employees: res.data,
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

  Future<void> _save(
    Future<void> Function() action,
    String okMessage,
    Emitter<EmployeeState> emit,
  ) async {
    emit(state.copyWith(saving: true, fieldErrors: const {}));
    try {
      await action();
      emit(state.copyWith(saving: false, notice: Notice(okMessage)));
      add(const EmployeeLoadRequested(silent: true));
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

  Future<void> _onCreate(
    EmployeeCreateRequested event,
    Emitter<EmployeeState> emit,
  ) => _save(
    () => repository.createEmployee(event.params),
    'Employee created successfully',
    emit,
  );

  Future<void> _onUpdate(
    EmployeeUpdateRequested event,
    Emitter<EmployeeState> emit,
  ) => _save(
    () => repository.updateEmployee(event.params),
    'Employee updated successfully',
    emit,
  );

  Future<void> _onDelete(
    EmployeeDeleteRequested event,
    Emitter<EmployeeState> emit,
  ) async {
    try {
      await repository.deleteEmployee(event.id);
      emit(
        state.copyWith(
          employees: state.employees.where((e) => e.id != event.id).toList(),
          notice: Notice('Employee deleted successfully'),
        ),
      );
    } catch (e) {
      emit(state.copyWith(notice: Notice(errorText(e), isError: true)));
    }
  }
}
