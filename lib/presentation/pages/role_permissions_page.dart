import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/permissions.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/notice.dart';
import '../../data/model/role_model.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/role/role_bloc.dart';
import '../bloc/role/role_event.dart';
import '../bloc/role/role_state.dart';
import '../widgets/common.dart';

/// Permission matrix of one role. The Super Admin ticks what the role may do.
/// The change is saved in the database and works at once on the next request.
class RolePermissionsPage extends StatefulWidget {
  const RolePermissionsPage({super.key, required this.role});

  final RoleModel role;

  @override
  State<RolePermissionsPage> createState() => _RolePermissionsPageState();
}

class _RolePermissionsPageState extends State<RolePermissionsPage> {
  @override
  void initState() {
    super.initState();
    context.read<RoleBloc>().add(
      RolePermissionsRequested(roleId: widget.role.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final isOwnRole = auth.session?.user.roleId == widget.role.id;
    final editable = auth.has(Perm.roleManage) && !isOwnRole;

    return BlocListener<RoleBloc, RoleState>(
      listenWhen: (p, c) =>
          p.saving && !c.saving && c.notice != null && !c.notice!.isError,
      listener: (context, state) => Navigator.of(context).pop(),
      child: Scaffold(
        appBar: AppBar(title: Text(widget.role.name)),
        bottomNavigationBar: editable
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: BlocBuilder<RoleBloc, RoleState>(
                    builder: (context, state) => SubmitButton(
                      label: 'Save permissions',
                      loading: state.saving,
                      onPressed: () => context.read<RoleBloc>().add(
                        RolePermissionsSaveRequested(roleId: widget.role.id),
                      ),
                    ),
                  ),
                ),
              )
            : null,
        body: BlocBuilder<RoleBloc, RoleState>(
          builder: (context, state) {
            if (state.permStatus == UsersStatus.loading ||
                state.permStatus == UsersStatus.initial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.permStatus == UsersStatus.error) {
              return ErrorView(
                state.permError ?? 'Could not load permissions',
                onRetry: () => context.read<RoleBloc>().add(
                  RolePermissionsRequested(roleId: widget.role.id),
                ),
              );
            }

            // group by module
            final groups = <String, List<PermissionModel>>{};
            for (final p in state.permissions) {
              groups.putIfAbsent(p.module, () => []).add(p);
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                if (isOwnRole)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withAlpha(30),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'This is your own role. You can view it, but you '
                      'cannot change it.',
                    ),
                  )
                else if (!editable)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey.withAlpha(30),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('View only'),
                  ),
                for (final entry in groups.entries) ...[
                  SectionTitle(pretty(entry.key)),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        for (final p in entry.value)
                          SwitchListTile(
                            title: Text(
                              p.description.isEmpty ? p.code : p.description,
                            ),
                            subtitle: Text(
                              p.code,
                              style: const TextStyle(fontSize: 11),
                            ),
                            value: state.selected.contains(p.id),
                            onChanged: editable
                                ? (_) => context.read<RoleBloc>().add(
                                    RolePermissionToggled(permissionId: p.id),
                                  )
                                : null,
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
