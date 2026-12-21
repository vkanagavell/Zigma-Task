import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/network_bloc.dart';
import 'core/theme/app_theme.dart';
import 'domain/repository/user_repository.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'presentation/bloc/auth/auth_state.dart';
import 'presentation/bloc/dashboard/dashboard_bloc.dart';
import 'presentation/bloc/employee/employee_bloc.dart';
import 'presentation/bloc/leave/leave_bloc.dart';
import 'presentation/bloc/report/report_bloc.dart';
import 'presentation/bloc/role/role_bloc.dart';
import 'presentation/bloc/task/task_bloc.dart';
import 'presentation/pages/auth_gate.dart';

class ZigmaApp extends StatelessWidget {
  const ZigmaApp({super.key, required this.repository});

  final UserRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<UserRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (_) =>
                AuthBloc(repository: repository)..add(const AuthStarted()),
          ),
          BlocProvider<NetworkBloc>.value(value: NetworkBloc()),
        ],
        child: const _Root(),
      ),
    );
  }
}

/// The feature BLoCs live ABOVE MaterialApp, so every pushed page can use them.
/// They are rebuilt (empty) whenever the logged in user changes, so one user
/// never sees the data of the previous user.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (p, c) => p.session?.user.id != c.session?.user.id,
      builder: (context, auth) {
        final repo = context.read<UserRepository>();
        return MultiBlocProvider(
          key: ValueKey('user-${auth.session?.user.id ?? 0}'),
          providers: [
            BlocProvider<DashboardBloc>(
              create: (_) => DashboardBloc(repository: repo),
            ),
            BlocProvider<TaskBloc>(create: (_) => TaskBloc(repository: repo)),
            BlocProvider<LeaveBloc>(create: (_) => LeaveBloc(repository: repo)),
            BlocProvider<EmployeeBloc>(
              create: (_) => EmployeeBloc(repository: repo),
            ),
            BlocProvider<RoleBloc>(create: (_) => RoleBloc(repository: repo)),
            BlocProvider<ReportBloc>(
              create: (_) => ReportBloc(repository: repo),
            ),
          ],
          child: MaterialApp(
            title: 'Zigma',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            home: const AuthGate(),
          ),
        );
      },
    );
  }
}
