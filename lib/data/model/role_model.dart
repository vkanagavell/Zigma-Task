import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';

class RoleModel extends Equatable {
  final int id;
  final String name;
  final String description;
  final bool isSystem;
  final bool isAdmin;
  final int userCount;
  final int permissionCount;

  const RoleModel({
    required this.id,
    required this.name,
    this.description = '',
    this.isSystem = false,
    this.isAdmin = false,
    this.userCount = 0,
    this.permissionCount = 0,
  });

  factory RoleModel.fromJson(Map<String, dynamic> j) => RoleModel(
    id: toInt(j['id']),
    name: (j['name'] ?? '').toString(),
    description: (j['description'] ?? '').toString(),
    isSystem: toInt(j['is_system']) == 1,
    isAdmin: toInt(j['is_admin']) > 0,
    userCount: toInt(j['user_count']),
    permissionCount: toInt(j['permission_count']),
  );

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    isSystem,
    isAdmin,
    userCount,
    permissionCount,
  ];
}

class PermissionModel extends Equatable {
  final int id;
  final String code;
  final String module;
  final String description;

  const PermissionModel({
    required this.id,
    required this.code,
    required this.module,
    this.description = '',
  });

  factory PermissionModel.fromJson(Map<String, dynamic> j) => PermissionModel(
    id: toInt(j['id']),
    code: (j['code'] ?? '').toString(),
    module: (j['module'] ?? '').toString(),
    description: (j['description'] ?? '').toString(),
  );

  @override
  List<Object?> get props => [id, code, module, description];
}
