import 'dart:async';

/// The network layer tells the app "the login is finished" through this
/// stream (for example when the refresh token is expired or cancelled).
/// AuthBloc listens to it and shows the login screen.
class SessionManager {
  SessionManager._();
  static final SessionManager instance = SessionManager._();

  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get onExpired => _controller.stream;

  void expire() => _controller.add(null);
}
