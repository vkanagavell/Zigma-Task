import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import 'home_shell.dart';
import 'login_page.dart';
import 'splash_page.dart';

/// Splash -> Login -> Home, decided by the AuthBloc.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.authenticated) return const HomeShell();
        if (state.status == AuthStatus.unauthenticated) {
          return const LoginPage();
        }
        return const SplashPage();
      },
    );
  }
}
