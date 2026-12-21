import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';

class EmployeeModel extends Equatable {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String department;
  final String designation;
  final String status;
  final int roleId;
  final String roleName;
  final int? managerId;
  final String? managerName;

  const EmployeeModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.department = '',
    this.designation = '',
    required this.status,
    required this.roleId,
    required this.roleName,
    this.managerId,
    this.managerName,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> j) => EmployeeModel(
    id: toInt(j['id']),
    name: (j['name'] ?? '').toString(),
    email: (j['email'] ?? '').toString(),
    phone: (j['phone'] ?? '').toString(),
    department: (j['department'] ?? '').toString(),
    designation: (j['designation'] ?? '').toString(),
    status: (j['status'] ?? 'active').toString(),
    roleId: toInt(j['role_id']),
    roleName: (j['role_name'] ?? '').toString(),
    managerId: toIntOrNull(j['manager_id']),
    managerName: toStr(j['manager_name']),
  );

  bool get isActive => status == 'active';

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    department,
    designation,
    status,
    roleId,
    roleName,
    managerId,
    managerName,
  ];
}
