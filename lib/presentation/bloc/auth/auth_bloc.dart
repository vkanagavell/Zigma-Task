import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../core/utils/api_exception.dart';
import '../../../core/utils/session_manager.dart';
import '../../../domain/repository/user_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final UserRepository repository;
  StreamSubscription<void>? _expiredSub;

  AuthBloc({required this.repository}) : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLogin);
    on<AuthProfileRefreshed>(_onProfileRefreshed);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthSessionExpired>(_onExpired);

    // the Dio interceptor says "refresh token refused" -> back to login
    _expiredSub = SessionManager.instance.onExpired.listen(
      (_) => add(const AuthSessionExpired()),
    );
  }

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final session = await repository.restoreSession();
    if (session == null) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
      return;
    }
    emit(AuthState(status: AuthStatus.authenticated, session: session));
    add(const AuthProfileRefreshed());
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(loading: true));
    try {
      final session = await repository.login(event.loginId, event.password);
      emit(AuthState(status: AuthStatus.authenticated, session: session));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          loading: false,
          errorMessage: e.message,
          fieldErrors: e.errors,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          loading: false,
          errorMessage: 'Something went wrong. Please try again',
        ),
      );
    }
  }

  /// Reads permissions again from the server, so a role change made by the
  /// Super Admin shows up in the app without a new login.
  Future<void> _onProfileRefreshed(
    AuthProfileRefreshed event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final session = await repository.refreshProfile();
      if (session != null && session != state.session) {
        emit(state.copyWith(session: session));
      }
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await repository.clearSession();
        emit(
          const AuthState(
            status: AuthStatus.unauthenticated,
            errorMessage: 'Your session has ended. Please login again',
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await repository.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> _onExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    if (state.status != AuthStatus.authenticated) return;
    await repository.clearSession();
    emit(
      const AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Your session has ended. Please login again',
      ),
    );
  }

  @override
  Future<void> close() async {
    await _expiredSub?.cancel();
    return super.close();
  }
}
