import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/permissions.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../widgets/common.dart';
import 'activity_page.dart';
import 'profile_page.dart';
import 'reports_page.dart';
import 'roles_page.dart';

/// Every row here appears only when the user has the permission.
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  void _go(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;

    Widget tile(IconData icon, String title, String sub, VoidCallback onTap) {
      return Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(sub),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
    }

    return Column(children: [
      Expanded(
          child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          tile(
            Icons.person_outline,
            'My profile',
            'Your details and permissions',
            () => _go(context, const ProfilePage()),
          ),
          if (auth.has(Perm.roleView))
            tile(
              Icons.admin_panel_settings_outlined,
              'Roles & permissions',
              'Create roles and choose what they can do',
              () => _go(context, const RolesPage()),
            ),
          if (auth.has(Perm.reportView))
            tile(
              Icons.bar_chart_rounded,
              'Reports',
              'Employees, tasks and leave overview',
              () => _go(context, const ReportsPage()),
            ),
          if (auth.hasAny(Perm.activityView))
            tile(
              Icons.monitor_heart_outlined,
              'Activity monitor',
              'Latest actions of your team',
              () => _go(context, const ActivityPage()),
            ),
          const SizedBox(height: 8),
          tile(Icons.logout, 'Logout', 'Sign out of this device', () async {
            final ok = await confirmDialog(
              context,
              title: 'Logout',
              message: 'Do you want to sign out?',
              confirmLabel: 'Logout',
            );
            if (ok && context.mounted) {
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            }
          }),
        /*  FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SizedBox(height: 12);
              }

              final info = snapshot.data!;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16, top: 4),
                child: Text(
                  'Ver.Code : ${info.version}  Ver.Number : ${info.buildNumber}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),*/
        ],
      ))
    ]);
  }
}
