import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/permissions.dart';
import '../../core/network/network_bloc.dart';
import '../../core/network/network_state.dart';
import '../../domain/repository/user_repository.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/dashboard/dashboard_bloc.dart';
import '../bloc/dashboard/dashboard_event.dart';
import '../bloc/leave/leave_bloc.dart';
import '../bloc/leave/leave_event.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../widgets/common.dart';
import '../widgets/utils.dart';
import 'dashboard_page.dart';
import 'employees_page.dart';
import 'leave_page.dart';
import 'more_page.dart';
import 'tasks_page.dart';

class _Dest {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;

  const _Dest(this.label, this.icon, this.selectedIcon, this.page);
}

/// The bottom navigation is built from the PERMISSIONS of the user.
/// There is no "if role == Manager" anywhere in the app.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // send things that were saved offline in the last session
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync(silent: true));
  }

  Future<void> _sync({bool silent = false}) async {
    final res = await context.read<UserRepository>().syncPending();
    if (!mounted) return;
    if (res.synced > 0 || res.failed > 0) {
      if (res.synced > 0) {
        context.read<TaskBloc>().add(const TaskLoadRequested(silent: true));
        context.read<LeaveBloc>().add(const LeaveLoadRequested(silent: true));
        context.read<DashboardBloc>().add(const DashboardLoadRequested());
      }
      final msg = res.failed == 0
          ? '${res.synced} offline change(s) synced'
          : '${res.synced} synced, ${res.failed} rejected by the server';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
      );
    } else if (!silent) {
      // nothing to do
    }
  }

  List<_Dest> _destinations(AuthState s) {
    final list = <_Dest>[];
    if (s.has(Perm.dashboardView)) {
      list.add(
        const _Dest(
          'Home',
          Icons.dashboard_outlined,
          Icons.dashboard_rounded,
          DashboardPage(),
        ),
      );
    }
    if (s.hasAny(Perm.taskView)) {
      list.add(
        const _Dest(
          'Tasks',
          Icons.task_alt_outlined,
          Icons.task_alt_rounded,
          TasksPage(),
        ),
      );
    }
    if (s.hasAny(Perm.leaveView)) {
      list.add(
        const _Dest(
          'Leave',
          Icons.event_available_outlined,
          Icons.event_available_rounded,
          LeavePage(),
        ),
      );
    }
    if (s.hasAny(Perm.employeeView)) {
      list.add(
        const _Dest(
          'Team',
          Icons.groups_outlined,
          Icons.groups_rounded,
          EmployeesPage(),
        ),
      );
    }
    list.add(
      const _Dest(
        'More',
        Icons.menu_rounded,
        Icons.menu_open_rounded,
        MorePage(),
      ),
    );
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NetworkBloc, NetworkState>(
      listenWhen: (p, c) => c is NetworkSuccess,
      listener: (context, state) => _sync(),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, auth) {
          final dests = _destinations(auth);
          final index = _index >= dests.length ? 0 : _index;

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) async {
              if (didPop) return;
              if (index != 0) {
                setState(() => _index = 0);
                return;
              } else {
                back(context);
              }
            },
            child: Scaffold(
              appBar: AppBar(
                title: Text(
                  dests[index].label == 'Home'
                      ? 'Dashboard'
                      : dests[index].label == 'Team'
                          ? 'Employees'
                          : dests[index].label == 'Leave'
                              ? 'Leave requests'
                              : dests[index].label,
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Center(
                      child: StatusChip(
                        auth.session?.user.roleName ?? '',
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    const OfflineBanner(),
                    Expanded(
                      child: IndexedStack(
                        index: index,
                        children: [
                          for (final d in dests)
                            KeyedSubtree(key: ValueKey(d.label), child: d.page),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: dests.length < 2
                  ? null
                  : NavigationBar(
                      selectedIndex: index,
                      onDestinationSelected: (i) => setState(() => _index = i),
                      destinations: [
                        for (final d in dests)
                          NavigationDestination(
                            icon: Icon(d.icon),
                            selectedIcon: Icon(d.selectedIcon),
                            label: d.label,
                          ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  Future<void> back(BuildContext context) async {
    bool? result = await Utils.showconfirmDialog(
      context: context,
      title: "Exit",
      message: "Are you sure you want to Exit?",
    );
    if (result != true || !mounted) return;
    if (result!) {
      if (Platform.isAndroid) {
        SystemNavigator.pop();
      } else if (Platform.isIOS) {
        exit(0);
      } else {
        Utils.back(context);
      }
    }
  }
}
