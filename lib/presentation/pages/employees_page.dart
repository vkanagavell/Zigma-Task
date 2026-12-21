import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/permissions.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/notice.dart';
import '../../data/model/employee_model.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/employee/employee_bloc.dart';
import '../bloc/employee/employee_event.dart';
import '../bloc/employee/employee_state.dart';
import '../widgets/common.dart';
import 'employee_form_page.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    context.read<EmployeeBloc>().add(const EmployeeLoadRequested());
  }

  Future<void> _refresh() async {
    final bloc = context.read<EmployeeBloc>();
    bloc.add(const EmployeeLoadRequested(silent: true));
    await bloc.stream.firstWhere((s) => s.status != UsersStatus.loading);
  }

  void _open([EmployeeModel? e]) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => EmployeeFormPage(employee: e)));
  }

  Future<void> _delete(EmployeeModel e) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete employee',
      message: 'Delete ${e.name}? This cannot be undone.',
    );
    if (ok && mounted) {
      context.read<EmployeeBloc>().add(EmployeeDeleteRequested(id: e.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final me = auth.session?.user.id ?? 0;

    return BlocListener<EmployeeBloc, EmployeeState>(
      listenWhen: (p, c) => c.notice != null && c.notice != p.notice,
      listener: (context, state) => showNotice(context, state.notice!),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: auth.has(Perm.employeeCreate)
            ? FloatingActionButton.extended(
                onPressed: () => _open(),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add employee'),
              )
            : null,
        body: BlocBuilder<EmployeeBloc, EmployeeState>(
          builder: (context, state) {
            if (state.employees.isEmpty) {
              if (state.status == UsersStatus.error) {
                return ErrorView(
                  state.errorMessage ?? 'Could not load employees',
                  onRetry: () => context.read<EmployeeBloc>().add(
                    const EmployeeLoadRequested(),
                  ),
                );
              }
              if (state.status != UsersStatus.success) {
                return const Center(child: CircularProgressIndicator());
              }
            }

            final q = _query.toLowerCase();
            final list = q.isEmpty
                ? state.employees
                : state.employees
                      .where(
                        (e) =>
                            e.name.toLowerCase().contains(q) ||
                            e.email.toLowerCase().contains(q) ||
                            e.department.toLowerCase().contains(q) ||
                            e.roleName.toLowerCase().contains(q),
                      )
                      .toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Search name, email, department or role',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: list.isEmpty
                        ? const EmptyView(
                            'No employees found',
                            icon: Icons.groups_outlined,
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                            itemCount: list.length + 1,
                            itemBuilder: (context, i) {
                              if (i == 0) {
                                return CachedNote(fromCache: state.fromCache);
                              }
                              final e = list[i - 1];
                              return _EmployeeCard(
                                employee: e,
                                canEdit: auth.has(Perm.employeeUpdate),
                                canDelete:
                                    auth.has(Perm.employeeDelete) && e.id != me,
                                onTap: () => _open(e),
                                onDelete: () => _delete(e),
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

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({
    required this.employee,
    required this.canEdit,
    required this.canDelete,
    required this.onTap,
    required this.onDelete,
  });

  final EmployeeModel employee;
  final bool canEdit;
  final bool canDelete;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final e = employee;
    final sub = [
      e.designation,
      e.department,
    ].where((s) => s.isNotEmpty).join('  •  ');
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: canEdit ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(initials(e.name)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (sub.isNotEmpty)
                      Text(sub, style: const TextStyle(color: Colors.black54)),
                    Text(
                      e.email,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        StatusChip(
                          e.roleName,
                          Theme.of(context).colorScheme.primary,
                        ),
                        StatusChip(pretty(e.status), statusColor(e.status)),
                      ],
                    ),
                  ],
                ),
              ),
              if (canDelete)
                PopupMenuButton<String>(
                  onSelected: (_) => onDelete(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
