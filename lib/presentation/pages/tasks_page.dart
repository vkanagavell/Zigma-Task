import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/permissions.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/notice.dart';
import '../../data/model/task_model.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../bloc/task/task_state.dart';
import '../widgets/common.dart';
import 'task_form_page.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String _filter = '';

  static const _filters = <String, String>{
    '': 'All',
    'pending': 'Pending',
    'in_progress': 'In progress',
    'completed': 'Completed',
  };

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(const TaskLoadRequested());
  }

  Future<void> _refresh() async {
    final bloc = context.read<TaskBloc>();
    bloc.add(const TaskLoadRequested(silent: true));
    await bloc.stream.firstWhere((s) => s.status != UsersStatus.loading);
  }

  Future<void> _changeStatus(TaskModel t) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in const ['pending', 'in_progress', 'completed'])
              ListTile(
                leading: Icon(
                  s == t.status
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: statusColor(s),
                ),
                title: Text(pretty(s)),
                onTap: () => Navigator.pop(ctx, s),
              ),
          ],
        ),
      ),
    );
    if (picked != null && picked != t.status && mounted) {
      context.read<TaskBloc>().add(TaskStatusChanged(id: t.id, status: picked));
    }
  }

  Future<void> _delete(TaskModel t) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete task',
      message: 'Delete "${t.title}"?',
    );
    if (ok && mounted) {
      context.read<TaskBloc>().add(TaskDeleteRequested(id: t.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final me = auth.session?.user.id ?? 0;

    return BlocListener<TaskBloc, TaskState>(
      listenWhen: (p, c) => c.notice != null && c.notice != p.notice,
      listener: (context, state) => showNotice(context, state.notice!),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: auth.has(Perm.taskAssign)
            ? FloatingActionButton.extended(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const TaskFormPage())),
                icon: const Icon(Icons.add_task),
                label: const Text('Assign task'),
              )
            : null,
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state.tasks.isEmpty) {
              if (state.status == UsersStatus.error) {
                return ErrorView(
                  state.errorMessage ?? 'Could not load tasks',
                  onRetry: () =>
                      context.read<TaskBloc>().add(const TaskLoadRequested()),
                );
              }
              if (state.status != UsersStatus.success) {
                return const Center(child: CircularProgressIndicator());
              }
            }

            final list = _filter.isEmpty
                ? state.tasks
                : state.tasks.where((t) => t.status == _filter).toList();

            return Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      for (final e in _filters.entries)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(e.value),
                            selected: _filter == e.key,
                            onSelected: (_) => setState(() => _filter = e.key),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: list.isEmpty
                        ? const EmptyView(
                            'No tasks here',
                            icon: Icons.task_alt_outlined,
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                            itemCount: list.length + 1,
                            itemBuilder: (context, i) {
                              if (i == 0) {
                                return CachedNote(fromCache: state.fromCache);
                              }
                              final t = list[i - 1];
                              return _TaskCard(
                                task: t,
                                showAssignee: t.assignedTo != me,
                                canStatus:
                                    auth.has(Perm.taskUpdateStatus) &&
                                    (t.assignedTo == me ||
                                        auth.has(Perm.taskViewAll)),
                                canDelete: auth.has(Perm.taskDelete),
                                onStatus: () => _changeStatus(t),
                                onDelete: () => _delete(t),
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.showAssignee,
    required this.canStatus,
    required this.canDelete,
    required this.onStatus,
    required this.onDelete,
  });

  final TaskModel task;
  final bool showAssignee;
  final bool canStatus;
  final bool canDelete;
  final VoidCallback onStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = task;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    t.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (t.queued)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.cloud_upload_outlined,
                      size: 18,
                      color: Colors.orange,
                    ),
                  ),
                if (canDelete)
                  SizedBox(
                    width: 32,
                    height: 24,
                    child: PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      onSelected: (_) => onDelete(),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ),
              ],
            ),
            if (t.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                t.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black54),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusChip(pretty(t.status), statusColor(t.status)),
                StatusChip(
                  '${pretty(t.priority)} priority',
                  priorityColor(t.priority),
                ),
                if (t.dueDate != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.event,
                        size: 14,
                        color: t.isOverdue ? Colors.red : Colors.black45,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${t.isOverdue ? 'Overdue  ' : ''}${fmtDate(t.dueDate)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: t.isOverdue ? Colors.red : Colors.black54,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (showAssignee && (t.assignedToName ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 15,
                    color: Colors.black45,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Assigned to ${t.assignedToName}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ],
            if (canStatus) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onStatus,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Update status'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
