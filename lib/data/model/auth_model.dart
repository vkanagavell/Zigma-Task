import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';

class UserModel extends Equatable {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? department;
  final String? designation;
  final int roleId;
  final String roleName;
  final int? managerId;
  final String? managerName;

  const UserModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.department,
    this.designation,
    required this.roleId,
    required this.roleName,
    this.managerId,
    this.managerName,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: toInt(j['id']),
    name: (j['name'] ?? '').toString(),
    email: toStr(j['email']),
    phone: toStr(j['phone']),
    department: toStr(j['department']),
    designation: toStr(j['designation']),
    roleId: toInt(j['role_id']),
    roleName: (j['role_name'] ?? '').toString(),
    managerId: toIntOrNull(j['manager_id']),
    managerName: toStr(j['manager_name']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'department': department,
    'designation': designation,
    'role_id': roleId,
    'role_name': roleName,
    'manager_id': managerId,
    'manager_name': managerName,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    department,
    designation,
    roleId,
    roleName,
    managerId,
    managerName,
  ];
}

/// The logged in user and the permission codes of his role.
class AuthSession extends Equatable {
  final UserModel user;
  final List<String> permissions;

  const AuthSession({required this.user, required this.permissions});

  bool has(String code) => permissions.contains(code);

  bool hasAny(Iterable<String> codes) => codes.any(permissions.contains);

  factory AuthSession.fromJson(Map<String, dynamic> j) => AuthSession(
    user: UserModel.fromJson(toMap(j['user'])),
    permissions: ((j['permissions'] ?? []) as List)
        .map((e) => e.toString())
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'permissions': permissions,
  };

  @override
  List<Object?> get props => [user, permissions];
}
