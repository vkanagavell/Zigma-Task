import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/permissions.dart';
import '../../data/model/employee_model.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/employee/employee_bloc.dart';
import '../bloc/employee/employee_event.dart';
import '../bloc/employee/employee_state.dart';
import '../bloc/role/role_bloc.dart';
import '../bloc/role/role_event.dart';
import '../bloc/role/role_state.dart';
import '../widgets/common.dart';

/// Create (employee == null) or edit an employee.
/// Role and manager can be chosen only with the employee.set_role permission.
class EmployeeFormPage extends StatefulWidget {
  const EmployeeFormPage({super.key, this.employee});

  final EmployeeModel? employee;

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _dept;
  late final TextEditingController _desig;
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _hide = true;
  String _status = 'active';
  int? _roleId;
  int? _managerId;

  bool get _isEdit => widget.employee != null;

  @override
  void initState() {
    super.initState();
    final e = widget.employee;
    _name = TextEditingController(text: e?.name ?? '');
    _email = TextEditingController(text: e?.email ?? '');
    _phone = TextEditingController(text: e?.phone ?? '');
    _dept = TextEditingController(text: e?.department ?? '');
    _desig = TextEditingController(text: e?.designation ?? '');
    _status = e?.status ?? 'active';
    _roleId = e?.roleId;
    _managerId = e?.managerId;

    final auth = context.read<AuthBloc>().state;
    if (auth.has(Perm.employeeSetRole)) {
      if (context.read<RoleBloc>().state.roles.isEmpty &&
          auth.has(Perm.roleView)) {
        context.read<RoleBloc>().add(const RoleLoadRequested());
      }
      if (context.read<EmployeeBloc>().state.employees.isEmpty) {
        context.read<EmployeeBloc>().add(const EmployeeLoadRequested());
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _dept, _desig, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---- same rules as employee_create.php
  String? _vName(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Name is required';
    if (!RegExp(r'^[a-zA-Z0-9_ ]{2,50}$').hasMatch(s)) {
      return 'Only letters, numbers, spaces and underscores (2 to 50)';
    }
    return null;
  }

  String? _vEmail(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Email is required';
    if (s.length > 50 ||
        !RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
            .hasMatch(s)) {
      return 'Invalid email format';
    }
    return null;
  }

  String? _vPhone(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Mobile number is required';
    if (!RegExp(r'^[0-9]{10}$').hasMatch(s)) return 'Only 10 digit number';
    return null;
  }

  String? _vText(String? v) {
    final s = (v ?? '').trim();
    if (!RegExp(r'^[a-zA-Z0-9 _.-]{0,50}$').hasMatch(s)) {
      return 'Invalid characters';
    }
    return null;
  }

  String? _vPass(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return _isEdit ? null : 'Password is required';
    if (s.length < 8) return 'Minimum length is 8';
    if (s.length > 20) return 'Maximum length is 20';
    if (!RegExp(r'[0-9]').hasMatch(s)) return 'Must include a number';
    if (!RegExp(r'[a-zA-Z]').hasMatch(s)) return 'Must include a letter';
    return null;
  }

  String? _vPass2(String? v) {
    if (_pass.text.isEmpty && !_isEdit) return 'Confirm the password';
    if ((v ?? '') != _pass.text) return 'Passwords do not match';
    return null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final canSetRole = context.read<AuthBloc>().state.has(Perm.employeeSetRole);

    final params = <String, dynamic>{
      if (_isEdit) 'id': widget.employee!.id,
      'name': _name.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim(),
      'department': _dept.text.trim(),
      'designation': _desig.text.trim(),
      if (!_isEdit || _pass.text.isNotEmpty) ...{
        'password': _pass.text,
        'confirmpwd': _pass2.text,
      },
      if (_isEdit) 'status': _status,
      if (canSetRole && _roleId != null) 'role_id': _roleId,
      if (canSetRole && (_isEdit || _managerId != null))
        'manager_id': _managerId?.toString() ?? '',
    };

    final bloc = context.read<EmployeeBloc>();
    bloc.add(
      _isEdit
          ? EmployeeUpdateRequested(params: params)
          : EmployeeCreateRequested(params: params),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final canSetRole = auth.has(Perm.employeeSetRole);

    return BlocListener<EmployeeBloc, EmployeeState>(
      listenWhen: (p, c) =>
          p.saving && !c.saving && c.notice != null && !c.notice!.isError,
      listener: (context, state) => Navigator.of(context).pop(),
      child: Scaffold(
        appBar: AppBar(title: Text(_isEdit ? 'Edit employee' : 'Add employee')),
        body: SafeArea(
          child: BlocBuilder<EmployeeBloc, EmployeeState>(
            builder: (context, state) {
              final err = state.fieldErrors;
              return Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    AppField(
                      controller: _name,
                      label: 'Full name',
                      validator: _vName,
                      errorText: err['name'],
                    ),
                    AppField(
                      controller: _email,
                      label: 'Email',
                      keyboardType: TextInputType.emailAddress,
                      validator: _vEmail,
                      errorText: err['email'],
                    ),
                    AppField(
                      controller: _phone,
                      label: 'Mobile number',
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      validator: _vPhone,
                      errorText: err['phone'],
                    ),
                    AppField(
                      controller: _dept,
                      label: 'Department',
                      validator: _vText,
                      errorText: err['department'],
                    ),
                    AppField(
                      controller: _desig,
                      label: 'Designation',
                      validator: _vText,
                      errorText: err['designation'],
                    ),
                    if (canSetRole) ...[
                      BlocBuilder<RoleBloc, RoleState>(
                        builder: (context, rs) => PickerField<int>(
                          label: 'Role',
                          items: rs.roles
                              .where((r) => !r.isAdmin)
                              .map((r) => PickerItem<int>(r.id, r.name))
                              .toList(),
                          value: _roleId,
                          errorText: err['role_id'],
                          onChanged: (v) => setState(() => _roleId = v),
                        ),
                      ),
                      PickerField<int>(
                        label: 'Manager',
                        noneLabel: 'No manager',
                        items: state.employees
                            .where(
                              (e) => e.isActive && e.id != widget.employee?.id,
                            )
                            .map(
                              (e) => PickerItem<int>(
                                e.id,
                                '${e.name}  (${e.roleName})',
                              ),
                            )
                            .toList(),
                        value: _managerId,
                        errorText: err['manager_id'],
                        onChanged: (v) => setState(() => _managerId = v),
                      ),
                    ],
                    if (_isEdit)
                      PickerField<String>(
                        label: 'Status',
                        items: const [
                          PickerItem('active', 'Active'),
                          PickerItem('inactive', 'Inactive'),
                        ],
                        value: _status,
                        errorText: err['status'],
                        onChanged: (v) => setState(() => _status = v ?? 'active'),
                      ),
                    AppField(
                      controller: _pass,
                      label: _isEdit
                          ? 'New password (leave empty to keep)'
                          : 'Password',
                      obscure: _hide,
                      validator: _vPass,
                      errorText: err['password'],
                      suffix: IconButton(
                        icon: Icon(
                          _hide ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    AppField(
                      controller: _pass2,
                      label: 'Confirm password',
                      obscure: _hide,
                      validator: _vPass2,
                      errorText: err['confirmpwd'],
                    ),
                    const SizedBox(height: 4),
                    SubmitButton(
                      label: _isEdit ? 'Save changes' : 'Create employee',
                      loading: state.saving,
                      onPressed: _submit,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
