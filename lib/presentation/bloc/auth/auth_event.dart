import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoginRequested extends AuthEvent {
  final String loginId;
  final String password;

  const AuthLoginRequested({required this.loginId, required this.password});

  @override
  List<Object?> get props => [loginId, password];
}

class AuthProfileRefreshed extends AuthEvent {
  const AuthProfileRefreshed();
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired();
}
