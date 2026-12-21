import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/permissions.dart';
import '../../core/utils/notice.dart';
import '../../data/model/role_model.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/role/role_bloc.dart';
import '../bloc/role/role_event.dart';
import '../bloc/role/role_state.dart';
import '../widgets/common.dart';
import 'role_permissions_page.dart';

class RolesPage extends StatefulWidget {
  const RolesPage({super.key});

  @override
  State<RolesPage> createState() => _RolesPageState();
}

class _RolesPageState extends State<RolesPage> {
  @override
  void initState() {
    super.initState();
    context.read<RoleBloc>().add(const RoleLoadRequested());
  }

  Future<void> _refresh() async {
    final bloc = context.read<RoleBloc>();
    bloc.add(const RoleLoadRequested(silent: true));
    await bloc.stream.firstWhere((s) => s.status != UsersStatus.loading);
  }

  Future<void> _edit([RoleModel? role]) async {
    final name = TextEditingController(text: role?.name ?? '');
    final desc = TextEditingController(text: role?.description ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(role == null ? 'New role' : 'Edit role'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              enabled: !(role?.isSystem ?? false),
              maxLength: 30,
              decoration: const InputDecoration(
                labelText: 'Role name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: desc,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final n = name.text.trim();
    final d = desc.text.trim();
    name.dispose();
    desc.dispose();
    if (ok == true && mounted) {
      context.read<RoleBloc>().add(
        RoleSaveRequested(id: role?.id ?? 0, name: n, description: d),
      );
    }
  }

  Future<void> _delete(RoleModel r) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete role',
      message: 'Delete the role "${r.name}"?',
    );
    if (ok && mounted) {
      context.read<RoleBloc>().add(RoleDeleteRequested(id: r.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final canManage = auth.has(Perm.roleManage);

    return BlocListener<RoleBloc, RoleState>(
      listenWhen: (p, c) => c.notice != null && c.notice != p.notice,
      listener: (context, state) => showNotice(context, state.notice!),
      child: Scaffold(
        appBar: AppBar(title: const Text('Roles & permissions')),
        floatingActionButton: canManage
            ? FloatingActionButton.extended(
                onPressed: () => _edit(),
                icon: const Icon(Icons.add),
                label: const Text('New role'),
              )
            : null,
        body: BlocBuilder<RoleBloc, RoleState>(
          builder: (context, state) {
            if (state.roles.isEmpty) {
              if (state.status == UsersStatus.error) {
                return ErrorView(
                  state.errorMessage ?? 'Could not load roles',
                  onRetry: () =>
                      context.read<RoleBloc>().add(const RoleLoadRequested()),
                );
              }
              if (state.status != UsersStatus.success) {
                return const Center(child: CircularProgressIndicator());
              }
            }
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                itemCount: state.roles.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) return CachedNote(fromCache: state.fromCache);
                  final r = state.roles[i - 1];
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RolePermissionsPage(role: r),
                        ),
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              r.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (r.isSystem)
                            const StatusChip('System', Colors.blueGrey),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (r.description.isNotEmpty) Text(r.description),
                          const SizedBox(height: 2),
                          Text(
                            '${r.userCount} user(s)  •  ${r.permissionCount} permissions',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      trailing: canManage
                          ? PopupMenuButton<String>(
                              onSelected: (v) =>
                                  v == 'edit' ? _edit(r) : _delete(r),
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                if (!r.isSystem)
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                              ],
                            )
                          : const Icon(Icons.chevron_right),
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
