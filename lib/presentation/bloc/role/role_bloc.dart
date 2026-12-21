import 'package:bloc/bloc.dart';

import '../../../core/utils/api_exception.dart';
import '../../../core/utils/notice.dart';
import '../../../domain/repository/user_repository.dart';
import 'role_event.dart';
import 'role_state.dart';

class RoleBloc extends Bloc<RoleEvent, RoleState> {
  final UserRepository repository;

  RoleBloc({required this.repository}) : super(const RoleState()) {
    on<RoleLoadRequested>(_onLoad);
    on<RoleSaveRequested>(_onSave);
    on<RoleDeleteRequested>(_onDelete);
    on<RolePermissionsRequested>(_onPermissions);
    on<RolePermissionToggled>(_onToggle);
    on<RolePermissionsSaveRequested>(_onSavePermissions);
  }

  Future<void> _onLoad(RoleLoadRequested event, Emitter<RoleState> emit) async {
    if (!event.silent && state.roles.isEmpty) {
      emit(state.copyWith(status: UsersStatus.loading));
    }
    try {
      final res = await repository.getRoles();
      emit(
        state.copyWith(
          status: UsersStatus.success,
          roles: res.data,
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

  Future<void> _onSave(RoleSaveRequested event, Emitter<RoleState> emit) async {
    emit(state.copyWith(saving: true));
    try {
      await repository.saveRole({
        if (event.id > 0) 'id': event.id,
        'name': event.name,
        'description': event.description,
      });
      emit(
        state.copyWith(
          saving: false,
          notice: Notice(
            event.id > 0
                ? 'Role updated successfully'
                : 'Role created successfully',
          ),
        ),
      );
      add(const RoleLoadRequested(silent: true));
    } catch (e) {
      emit(
        state.copyWith(
          saving: false,
          notice: Notice(errorText(e), isError: true),
        ),
      );
    }
  }

  Future<void> _onDelete(
    RoleDeleteRequested event,
    Emitter<RoleState> emit,
  ) async {
    try {
      await repository.deleteRole(event.id);
      emit(
        state.copyWith(
          roles: state.roles.where((r) => r.id != event.id).toList(),
          notice: Notice('Role deleted successfully'),
        ),
      );
    } catch (e) {
      emit(state.copyWith(notice: Notice(errorText(e), isError: true)));
    }
  }

  Future<void> _onPermissions(
    RolePermissionsRequested event,
    Emitter<RoleState> emit,
  ) async {
    emit(
      state.copyWith(permStatus: UsersStatus.loading, selected: const <int>{}),
    );
    try {
      final all = await repository.getPermissions();
      final mine = await repository.getRolePermissionIds(event.roleId);
      emit(
        state.copyWith(
          permStatus: UsersStatus.success,
          permissions: all.data,
          selected: mine.data.toSet(),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(permStatus: UsersStatus.error, permError: errorText(e)),
      );
    }
  }

  void _onToggle(RolePermissionToggled event, Emitter<RoleState> emit) {
    final next = Set<int>.from(state.selected);
    if (!next.add(event.permissionId)) next.remove(event.permissionId);
    emit(state.copyWith(selected: next));
  }

  Future<void> _onSavePermissions(
    RolePermissionsSaveRequested event,
    Emitter<RoleState> emit,
  ) async {
    emit(state.copyWith(saving: true));
    try {
      await repository.saveRolePermissions(
        event.roleId,
        state.selected.toList()..sort(),
      );
      emit(
        state.copyWith(
          saving: false,
          notice: Notice('Permissions saved successfully'),
        ),
      );
      add(const RoleLoadRequested(silent: true));
    } on ApiException catch (e) {
      emit(
        state.copyWith(saving: false, notice: Notice(e.message, isError: true)),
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
}
