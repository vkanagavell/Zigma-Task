import 'package:equatable/equatable.dart';

import '../../../core/utils/notice.dart';
import '../../../data/model/role_model.dart';

class RoleState extends Equatable {
  final UsersStatus status;
  final List<RoleModel> roles;
  final bool fromCache;
  final bool saving;
  final Notice? notice;
  final String? errorMessage;
  final int loadedAt;

  // permission screen
  final UsersStatus permStatus;
  final List<PermissionModel> permissions;
  final Set<int> selected;
  final String? permError;

  const RoleState({
    this.status = UsersStatus.initial,
    this.roles = const [],
    this.fromCache = false,
    this.saving = false,
    this.notice,
    this.errorMessage,
    this.loadedAt = 0,
    this.permStatus = UsersStatus.initial,
    this.permissions = const [],
    this.selected = const {},
    this.permError,
  });

  RoleState copyWith({
    UsersStatus? status,
    List<RoleModel>? roles,
    bool? fromCache,
    bool? saving,
    Notice? notice,
    String? errorMessage,
    int? loadedAt,
    UsersStatus? permStatus,
    List<PermissionModel>? permissions,
    Set<int>? selected,
    String? permError,
  }) {
    return RoleState(
      status: status ?? this.status,
      roles: roles ?? this.roles,
      fromCache: fromCache ?? this.fromCache,
      saving: saving ?? this.saving,
      notice: notice ?? this.notice,
      errorMessage: errorMessage ?? this.errorMessage,
      loadedAt: loadedAt ?? this.loadedAt,
      permStatus: permStatus ?? this.permStatus,
      permissions: permissions ?? this.permissions,
      selected: selected ?? this.selected,
      permError: permError ?? this.permError,
    );
  }

  @override
  List<Object?> get props => [
    status,
    roles,
    fromCache,
    saving,
    notice,
    errorMessage,
    loadedAt,
    permStatus,
    permissions,
    selected,
    permError,
  ];
}
