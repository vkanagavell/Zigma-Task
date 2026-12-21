import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/notice.dart';
import '../bloc/report/report_bloc.dart';
import '../bloc/report/report_event.dart';
import '../bloc/report/report_state.dart';
import '../widgets/common.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  @override
  void initState() {
    super.initState();
    context.read<ReportBloc>().add(const ReportLoadRequested());
  }

  Future<void> _refresh() async {
    final bloc = context.read<ReportBloc>();
    bloc.add(const ReportLoadRequested());
    await bloc.stream.firstWhere((s) => s.status != UsersStatus.loading);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: BlocBuilder<ReportBloc, ReportState>(
        builder: (context, state) {
          final r = state.report;
          if (r == null) {
            if (state.status == UsersStatus.error) {
              return ErrorView(
                state.errorMessage ?? 'Could not load the report',
                onRetry: () =>
                    context.read<ReportBloc>().add(const ReportLoadRequested()),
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
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Active employees',
                        value: r.employees['active'] ?? 0,
                        color: statusColor('active'),
                        icon: Icons.person,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        label: 'Inactive',
                        value: r.employees['inactive'] ?? 0,
                        color: statusColor('inactive'),
                        icon: Icons.person_off_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        label: 'Overdue tasks',
                        value: r.tasksOverdue,
                        color: const Color(0xFFC62828),
                        icon: Icons.warning_amber_rounded,
                      ),
                    ),
                  ],
                ),
                _Bars(
                  title: 'Employees per role',
                  data: r.employeesPerRole,
                  color: (_) => primary,
                ),
                _Bars(
                  title: 'Tasks by status',
                  data: r.tasksByStatus,
                  color: statusColor,
                ),
                _Bars(
                  title: 'Tasks by priority',
                  data: r.tasksByPriority,
                  color: priorityColor,
                ),
                _Bars(
                  title: 'Leave requests',
                  data: r.leavesByStatus,
                  color: statusColor,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A simple horizontal bar chart made with plain widgets (no chart package).
class _Bars extends StatelessWidget {
  const _Bars({required this.title, required this.data, required this.color});

  final String title;
  final Map<String, int> data;
  final Color Function(String key) color;

  @override
  Widget build(BuildContext context) {
    final maxValue = data.values.fold<int>(0, (a, b) => b > a ? b : a);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                for (final e in data.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 96,
                          child: Text(
                            pretty(e.key),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Stack(
                              children: [
                                Container(height: 14, color: Colors.black12),
                                FractionallySizedBox(
                                  widthFactor: maxValue == 0
                                      ? 0
                                      : e.value / maxValue,
                                  child: Container(
                                    height: 14,
                                    color: color(e.key),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 36,
                          child: Text(
                            '${e.value}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
