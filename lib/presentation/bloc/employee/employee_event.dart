import 'package:equatable/equatable.dart';

abstract class EmployeeEvent extends Equatable {
  const EmployeeEvent();

  @override
  List<Object?> get props => [];
}

class EmployeeLoadRequested extends EmployeeEvent {
  final bool silent;

  const EmployeeLoadRequested({this.silent = false});

  @override
  List<Object?> get props => [silent];
}

class EmployeeCreateRequested extends EmployeeEvent {
  final Map<String, dynamic> params;

  const EmployeeCreateRequested({required this.params});

  @override
  List<Object?> get props => [params];
}

class EmployeeUpdateRequested extends EmployeeEvent {
  final Map<String, dynamic> params;

  const EmployeeUpdateRequested({required this.params});

  @override
  List<Object?> get props => [params];
}

class EmployeeDeleteRequested extends EmployeeEvent {
  final int id;

  const EmployeeDeleteRequested({required this.id});

  @override
  List<Object?> get props => [id];
}
