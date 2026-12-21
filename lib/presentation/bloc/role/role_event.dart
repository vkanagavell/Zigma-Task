import 'package:equatable/equatable.dart';

abstract class RoleEvent extends Equatable {
  const RoleEvent();

  @override
  List<Object?> get props => [];
}

class RoleLoadRequested extends RoleEvent {
  final bool silent;

  const RoleLoadRequested({this.silent = false});

  @override
  List<Object?> get props => [silent];
}

class RoleSaveRequested extends RoleEvent {
  /// 0 = new role
  final int id;
  final String name;
  final String description;

  const RoleSaveRequested({
    this.id = 0,
    required this.name,
    this.description = '',
  });

  @override
  List<Object?> get props => [id, name, description];
}

class RoleDeleteRequested extends RoleEvent {
  final int id;

  const RoleDeleteRequested({required this.id});

  @override
  List<Object?> get props => [id];
}

/// opens the permission screen of one role
class RolePermissionsRequested extends RoleEvent {
  final int roleId;

  const RolePermissionsRequested({required this.roleId});

  @override
  List<Object?> get props => [roleId];
}

class RolePermissionToggled extends RoleEvent {
  final int permissionId;

  const RolePermissionToggled({required this.permissionId});

  @override
  List<Object?> get props => [permissionId];
}

class RolePermissionsSaveRequested extends RoleEvent {
  final int roleId;

  const RolePermissionsSaveRequested({required this.roleId});

  @override
  List<Object?> get props => [roleId];
}
