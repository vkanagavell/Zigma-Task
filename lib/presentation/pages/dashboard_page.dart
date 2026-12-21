import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/notice.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/dashboard/dashboard_bloc.dart';
import '../bloc/dashboard/dashboard_event.dart';
import '../bloc/dashboard/dashboard_state.dart';
import '../widgets/common.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(const DashboardLoadRequested());
  }

  Future<void> _refresh() async {
    final bloc = context.read<DashboardBloc>();
    bloc.add(const DashboardLoadRequested());
    await bloc.stream.firstWhere((s) => s.status != UsersStatus.loading);
  }

  String _subtitle(String? role, String? designation) {
    final parts = <String>[];
    if (role != null && role.isNotEmpty) parts.add(role);
    if (designation != null && designation.isNotEmpty) parts.add(designation);
    return parts.join('  •  ');
  }

  Widget _row(List<Widget> tiles) => Row(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: tiles[i]),
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.session?.user;
    final primary = Theme.of(context).colorScheme.primary;

    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final d = state.data;
        if (d == null) {
          if (state.status == UsersStatus.error) {
            return ErrorView(
              state.errorMessage ?? 'Could not load the dashboard',
              onRetry: () => context.read<DashboardBloc>().add(
                    const DashboardLoadRequested(),
                  ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              CachedNote(fromCache: state.fromCache),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white24,
                      child: Text(
                        initials(user?.name ?? ''),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Welcome,',
                            style: TextStyle(color: Colors.white70),
                          ),
                          Text(
                            user?.name ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            _subtitle(user?.roleName, user?.designation),
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SectionTitle('My tasks'),
              _row([
                StatTile(
                  label: 'Pending',
                  value: d.myTasks['pending'] ?? 0,
                  color: statusColor('pending'),
                  icon: Icons.hourglass_bottom,
                ),
                StatTile(
                  label: 'In progress',
                  value: d.myTasks['in_progress'] ?? 0,
                  color: statusColor('in_progress'),
                  icon: Icons.autorenew,
                ),
                StatTile(
                  label: 'Done',
                  value: d.myTasks['completed'] ?? 0,
                  color: statusColor('completed'),
                  icon: Icons.check_circle_outline,
                ),
              ]),
              const SectionTitle('My leave'),
              _row([
                StatTile(
                  label: 'Pending',
                  value: d.myLeaves['pending'] ?? 0,
                  color: statusColor('pending'),
                ),
                StatTile(
                  label: 'Approved',
                  value: d.myLeaves['approved'] ?? 0,
                  color: statusColor('approved'),
                ),
                StatTile(
                  label: 'Rejected',
                  value: d.myLeaves['rejected'] ?? 0,
                  color: statusColor('rejected'),
                ),
              ]),
              if (d.teamSize != null ||
                  d.teamTasks != null ||
                  d.pendingApprovals != null) ...[
                const SectionTitle('My team'),
                _row([
                  if (d.teamSize != null)
                    StatTile(
                      label: 'Team members',
                      value: d.teamSize!,
                      color: primary,
                      icon: Icons.groups_outlined,
                    ),
                  if (d.pendingApprovals != null)
                    StatTile(
                      label: 'Leave to approve',
                      value: d.pendingApprovals!,
                      color: statusColor('pending'),
                      icon: Icons.approval_outlined,
                    ),
                ]),
                if (d.teamTasks != null) ...[
                  const SizedBox(height: 10),
                  _row([
                    StatTile(
                      label: 'Team pending',
                      value: d.teamTasks!['pending'] ?? 0,
                      color: statusColor('pending'),
                    ),
                    StatTile(
                      label: 'In progress',
                      value: d.teamTasks!['in_progress'] ?? 0,
                      color: statusColor('in_progress'),
                    ),
                    StatTile(
                      label: 'Completed',
                      value: d.teamTasks!['completed'] ?? 0,
                      color: statusColor('completed'),
                    ),
                  ]),
                ],
              ],
              const SectionTitle('Recent tasks'),
              if (d.recentTasks.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No tasks yet',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              for (final t in d.recentTasks)
                Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      t.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text('Due: ${fmtDate(t.dueDate)}'),
                    trailing: StatusChip(
                      pretty(t.status),
                      statusColor(t.status),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
