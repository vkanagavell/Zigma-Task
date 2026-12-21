import 'package:equatable/equatable.dart';

import '../../../data/model/auth_model.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  final AuthStatus status;
  final AuthSession? session;
  final bool loading;
  final String? errorMessage;
  final Map<String, String> fieldErrors;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.session,
    this.loading = false,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  bool has(String code) => session?.has(code) ?? false;

  bool hasAny(List<String> codes) => session?.hasAny(codes) ?? false;

  /// errorMessage and fieldErrors are reset on every copyWith that does not set them
  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    bool clearSession = false,
    bool? loading,
    String? errorMessage,
    Map<String, String>? fieldErrors,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      loading: loading ?? this.loading,
      errorMessage: errorMessage,
      fieldErrors: fieldErrors ?? const {},
    );
  }

  @override
  List<Object?> get props => [
    status,
    session,
    loading,
    errorMessage,
    fieldErrors,
  ];
}
