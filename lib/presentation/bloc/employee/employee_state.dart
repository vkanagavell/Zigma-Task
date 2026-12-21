import 'package:equatable/equatable.dart';

import '../../../core/utils/notice.dart';
import '../../../data/model/employee_model.dart';

class EmployeeState extends Equatable {
  final UsersStatus status;
  final List<EmployeeModel> employees;
  final bool fromCache;
  final bool saving;
  final Map<String, String> fieldErrors;
  final Notice? notice;
  final String? errorMessage;
  final int loadedAt;

  const EmployeeState({
    this.status = UsersStatus.initial,
    this.employees = const [],
    this.fromCache = false,
    this.saving = false,
    this.fieldErrors = const {},
    this.notice,
    this.errorMessage,
    this.loadedAt = 0,
  });

  EmployeeState copyWith({
    UsersStatus? status,
    List<EmployeeModel>? employees,
    bool? fromCache,
    bool? saving,
    Map<String, String>? fieldErrors,
    Notice? notice,
    String? errorMessage,
    int? loadedAt,
  }) {
    return EmployeeState(
      status: status ?? this.status,
      employees: employees ?? this.employees,
      fromCache: fromCache ?? this.fromCache,
      saving: saving ?? this.saving,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      notice: notice ?? this.notice,
      errorMessage: errorMessage ?? this.errorMessage,
      loadedAt: loadedAt ?? this.loadedAt,
    );
  }

  @override
  List<Object?> get props => [
    status,
    employees,
    fromCache,
    saving,
    fieldErrors,
    notice,
    errorMessage,
    loadedAt,
  ];
}
