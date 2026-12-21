import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/permissions.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/notice.dart';
import '../../data/model/leave_model.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/leave/leave_bloc.dart';
import '../bloc/leave/leave_event.dart';
import '../bloc/leave/leave_state.dart';
import '../widgets/common.dart';
import 'leave_form_page.dart';

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});

  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage> {
  String _filter = '';

  static const _filters = <String, String>{
    '': 'All',
    'pending': 'Pending',
    'approved': 'Approved',
    'rejected': 'Rejected',
  };

  @override
  void initState() {
    super.initState();
    context.read<LeaveBloc>().add(const LeaveLoadRequested());
  }

  Future<void> _refresh() async {
    final bloc = context.read<LeaveBloc>();
    bloc.add(const LeaveLoadRequested(silent: true));
    await bloc.stream.firstWhere((s) => s.status != UsersStatus.loading);
  }

  Future<void> _review(LeaveModel l, String action) async {
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(action == 'approve' ? 'Approve leave' : 'Reject leave'),
        content: TextField(
          controller: note,
          maxLength: 255,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Note (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action == 'approve' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
    final text = note.text.trim();
    note.dispose();
    if (ok == true && mounted) {
      context.read<LeaveBloc>().add(
        LeaveReviewRequested(id: l.id, action: action, note: text),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final me = auth.session?.user.id ?? 0;

    return BlocListener<LeaveBloc, LeaveState>(
      listenWhen: (p, c) => c.notice != null && c.notice != p.notice,
      listener: (context, state) => showNotice(context, state.notice!),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: auth.has(Perm.leaveApply)
            ? FloatingActionButton.extended(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LeaveFormPage()),
                ),
                icon: const Icon(Icons.edit_calendar),
                label: const Text('Apply leave'),
              )
            : null,
        body: BlocBuilder<LeaveBloc, LeaveState>(
          builder: (context, state) {
            if (state.leaves.isEmpty) {
              if (state.status == UsersStatus.error) {
                return ErrorView(
                  state.errorMessage ?? 'Could not load leave requests',
                  onRetry: () =>
                      context.read<LeaveBloc>().add(const LeaveLoadRequested()),
                );
              }
              if (state.status != UsersStatus.success) {
                return const Center(child: CircularProgressIndicator());
              }
            }

            final list = _filter.isEmpty
                ? state.leaves
                : state.leaves.where((l) => l.status == _filter).toList();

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
                            'No leave requests',
                            icon: Icons.event_busy_outlined,
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                            itemCount: list.length + 1,
                            itemBuilder: (context, i) {
                              if (i == 0) {
                                return CachedNote(fromCache: state.fromCache);
                              }
                              final l = list[i - 1];
                              final canReview =
                                  auth.has(Perm.leaveApprove) &&
                                  l.status == 'pending' &&
                                  l.userId != me &&
                                  !l.queued;
                              return _LeaveCard(
                                leave: l,
                                isMine: l.userId == me,
                                canReview: canReview,
                                onApprove: () => _review(l, 'approve'),
                                onReject: () => _review(l, 'reject'),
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

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({
    required this.leave,
    required this.isMine,
    required this.canReview,
    required this.onApprove,
    required this.onReject,
  });

  final LeaveModel leave;
  final bool isMine;
  final bool canReview;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l = leave;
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
              children: [
                Expanded(
                  child: Text(
                    isMine ? 'My ${l.leaveType} leave' : l.userName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (l.queued)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.cloud_upload_outlined,
                      size: 18,
                      color: Colors.orange,
                    ),
                  ),
                StatusChip(
                  l.queued ? 'Waiting to sync' : pretty(l.status),
                  l.queued ? Colors.orange : statusColor(l.status),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (!isMine)
              Text(
                '${pretty(l.leaveType)} leave',
                style: const TextStyle(color: Colors.black54),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.date_range, size: 16, color: Colors.black45),
                const SizedBox(width: 6),
                Text(
                  '${fmtDate(l.startDate)}  to  ${fmtDate(l.endDate)}'
                  '   (${l.days} day${l.days == 1 ? '' : 's'})',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
            if (l.reason.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(l.reason, style: const TextStyle(color: Colors.black54)),
            ],
            if ((l.reviewNote ?? '').isNotEmpty ||
                l.reviewedByName != null) ...[
              const SizedBox(height: 6),
              Text(
                'Reviewed by ${l.reviewedByName ?? '-'}'
                '${(l.reviewNote ?? '').isNotEmpty ? ': ${l.reviewNote}' : ''}',
                style: const TextStyle(fontSize: 12, color: Colors.black45),
              ),
            ],
            if (canReview) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                    ),
                    child: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: onApprove,
                    child: const Text('Approve'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
