import 'package:equatable/equatable.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class TaskLoadRequested extends TaskEvent {
  /// silent = do not show the big loading circle (used after a change)
  final bool silent;

  const TaskLoadRequested({this.silent = false});

  @override
  List<Object?> get props => [silent];
}

class TaskCreateRequested extends TaskEvent {
  final Map<String, dynamic> params;

  const TaskCreateRequested({required this.params});

  @override
  List<Object?> get props => [params];
}

class TaskStatusChanged extends TaskEvent {
  final int id;
  final String status;

  const TaskStatusChanged({required this.id, required this.status});

  @override
  List<Object?> get props => [id, status];
}

class TaskDeleteRequested extends TaskEvent {
  final int id;

  const TaskDeleteRequested({required this.id});

  @override
  List<Object?> get props => [id];
}
