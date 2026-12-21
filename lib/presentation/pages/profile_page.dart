import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../bloc/auth/auth_bloc.dart';
import '../widgets/common.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AuthBloc>().state.session;
    if (session == null) return const Scaffold();
    final u = session.user;

    // group permission codes by module: "task.assign" -> task: assign
    final groups = <String, List<String>>{};
    for (final code in session.permissions) {
      final parts = code.split('.');
      groups
          .putIfAbsent(parts.first, () => [])
          .add(parts.length > 1 ? parts.sublist(1).join('.') : code);
    }

    Widget row(IconData icon, String label, String? value) {
      if (value == null || value.isEmpty) return const SizedBox.shrink();
      return ListTile(
        dense: true,
        leading: Icon(icon, size: 20),
        title: Text(label, style: const TextStyle(fontSize: 12)),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 15, color: Colors.black87),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  initials(u.name),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                u.name,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: StatusChip(
                  u.roleName,
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  row(Icons.email_outlined, 'Email', u.email),
                  row(Icons.phone_outlined, 'Mobile', u.phone),
                  row(Icons.apartment_outlined, 'Department', u.department),
                  row(Icons.badge_outlined, 'Designation', u.designation),
                  row(
                    Icons.supervisor_account_outlined,
                    'Manager',
                    u.managerName,
                  ),
                ],
              ),
            ),
            const SectionTitle('What I can do (from my role)'),
            for (final e in groups.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pretty(e.key),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final a in e.value)
                          Chip(
                            label: Text(
                              pretty(a),
                              style: const TextStyle(fontSize: 12),
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
