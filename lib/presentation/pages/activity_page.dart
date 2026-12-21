import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/notice.dart';
import '../bloc/report/report_bloc.dart';
import '../bloc/report/report_event.dart';
import '../bloc/report/report_state.dart';
import '../widgets/common.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  @override
  void initState() {
    super.initState();
    context.read<ReportBloc>().add(const ActivityLoadRequested());
  }

  Future<void> _refresh() async {
    final bloc = context.read<ReportBloc>();
    bloc.add(const ActivityLoadRequested());
    await bloc.stream.firstWhere(
      (s) => s.activityStatus != UsersStatus.loading,
    );
  }

  IconData _icon(String action) {
    if (action.startsWith('login')) return Icons.login;
    if (action.startsWith('task')) return Icons.task_alt;
    if (action.startsWith('leave')) return Icons.event_available;
    if (action.startsWith('employee')) return Icons.person_outline;
    if (action.startsWith('role')) return Icons.admin_panel_settings_outlined;
    return Icons.bolt;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity monitor')),
      body: SafeArea(
        child: BlocBuilder<ReportBloc, ReportState>(
          builder: (context, state) {
            if (state.activities.isEmpty) {
              if (state.activityStatus == UsersStatus.error) {
                return ErrorView(
                  state.activityError ?? 'Could not load activity',
                  onRetry: () => context.read<ReportBloc>().add(
                    const ActivityLoadRequested(),
                  ),
                );
              }
              if (state.activityStatus != UsersStatus.success) {
                return const Center(child: CircularProgressIndicator());
              }
            }
            return RefreshIndicator(
              onRefresh: _refresh,
              child: state.activities.isEmpty
                  ? const EmptyView('No activity yet')
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: state.activities.length + 1,
                      itemBuilder: (context, i) {
                        if (i == 0) return CachedNote(fromCache: state.fromCache);
                        final a = state.activities[i - 1];
                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              child: Icon(_icon(a.action), size: 20),
                            ),
                            title: Text(
                              a.details.isEmpty ? pretty(a.action) : a.details,
                            ),
                            subtitle: Text(
                              '${a.userName}  •  ${fmtDateTime(a.createdAt)}',
                            ),
                          ),
                        );
                      },
                    ),
            );
          },
        ),
      ),
    );
  }
}
