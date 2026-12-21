import 'package:equatable/equatable.dart';

abstract class LeaveEvent extends Equatable {
  const LeaveEvent();

  @override
  List<Object?> get props => [];
}

class LeaveLoadRequested extends LeaveEvent {
  final bool silent;

  const LeaveLoadRequested({this.silent = false});

  @override
  List<Object?> get props => [silent];
}

class LeaveApplyRequested extends LeaveEvent {
  final Map<String, dynamic> params;

  const LeaveApplyRequested({required this.params});

  @override
  List<Object?> get props => [params];
}

class LeaveReviewRequested extends LeaveEvent {
  final int id;

  /// approve | reject
  final String action;
  final String note;

  const LeaveReviewRequested({
    required this.id,
    required this.action,
    this.note = '',
  });

  @override
  List<Object?> get props => [id, action, note];
}
