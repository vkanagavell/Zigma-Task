import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'network_event.dart';
import 'network_state.dart';

/// Same structure as the reference NetworkBloc (singleton). It watches the
/// connection. When the phone comes back online, the home screen syncs the
/// offline queue.
class NetworkBloc extends Bloc<NetworkEvent, NetworkState> {
  NetworkBloc._() : super(NetworkInitial()) {
    on<NetworkObserve>(_observe);
    on<NetworkNotify>(_notifyStatus);
  }

  static final NetworkBloc _instance = NetworkBloc._();

  factory NetworkBloc() => _instance;

  StreamSubscription<List<ConnectivityResult>>? _sub;

  bool _isOnline(List<ConnectivityResult> list) =>
      list.any((r) => r != ConnectivityResult.none);

  Future<void> _observe(
    NetworkObserve event,
    Emitter<NetworkState> emit,
  ) async {
    await _sub?.cancel();
    final first = await Connectivity().checkConnectivity();
    add(NetworkNotify(isConnected: _isOnline(first)));
    _sub = Connectivity().onConnectivityChanged.listen(
      (list) => add(NetworkNotify(isConnected: _isOnline(list))),
    );
  }

  void _notifyStatus(NetworkNotify event, Emitter<NetworkState> emit) {
    event.isConnected ? emit(NetworkSuccess()) : emit(NetworkFailure());
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
