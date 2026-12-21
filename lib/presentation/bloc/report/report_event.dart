import 'package:equatable/equatable.dart';

abstract class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object?> get props => [];
}

class ReportLoadRequested extends ReportEvent {
  const ReportLoadRequested();
}

class ActivityLoadRequested extends ReportEvent {
  const ActivityLoadRequested();
}
