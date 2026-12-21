import 'package:equatable/equatable.dart';

import '../../../core/utils/notice.dart';
import '../../../data/model/report_model.dart';

class DashboardState extends Equatable {
  final UsersStatus status;
  final DashboardModel? data;
  final bool fromCache;
  final String? errorMessage;
  final int loadedAt;

  const DashboardState({
    this.status = UsersStatus.initial,
    this.data,
    this.fromCache = false,
    this.errorMessage,
    this.loadedAt = 0,
  });

  DashboardState copyWith({
    UsersStatus? status,
    DashboardModel? data,
    bool? fromCache,
    String? errorMessage,
    int? loadedAt,
  }) {
    return DashboardState(
      status: status ?? this.status,
      data: data ?? this.data,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: errorMessage ?? this.errorMessage,
      loadedAt: loadedAt ?? this.loadedAt,
    );
  }

  @override
  List<Object?> get props => [status, data, fromCache, errorMessage, loadedAt];
}
