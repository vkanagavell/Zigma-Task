import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/notice.dart';
import '../bloc/employee/employee_bloc.dart';
import '../bloc/employee/employee_event.dart';
import '../bloc/employee/employee_state.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../bloc/task/task_state.dart';
import '../widgets/common.dart';

/// Assign a task to a team member (needs the task.assign permission).
class TaskFormPage extends StatefulWidget {
  const TaskFormPage({super.key});

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  int? _assignee;
  String _priority = 'medium';
  DateTime? _due;
  String? _assigneeError;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<EmployeeBloc>();
    if (bloc.state.employees.isEmpty) {
      bloc.add(const EmployeeLoadRequested());
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _submit() {
    final okForm = _form.currentState!.validate();
    setState(
      () => _assigneeError = _assignee == null
          ? 'Choose who gets this task'
          : null,
    );
    if (!okForm || _assignee == null) return;

    context.read<TaskBloc>().add(
      TaskCreateRequested(
        params: {
          'title': _title.text.trim(),
          'description': _desc.text.trim(),
          'assigned_to': _assignee,
          'priority': _priority,
          if (_due != null) 'due_date': toYmd(_due!),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaskBloc, TaskState>(
      listenWhen: (p, c) =>
          p.saving && !c.saving && c.notice != null && !c.notice!.isError,
      listener: (context, state) => Navigator.of(context).pop(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Assign task')),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            final err = state.fieldErrors;
            return Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppField(
                    controller: _title,
                    label: 'Title',
                    errorText: err['title'],
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.isEmpty) return 'Title is required';
                      if (s.length < 3 || s.length > 150) {
                        return 'Title must be 3 to 150 characters';
                      }
                      return null;
                    },
                  ),
                  AppField(
                    controller: _desc,
                    label: 'Description (optional)',
                    maxLines: 3,
                    errorText: err['description'],
                  ),
                  BlocBuilder<EmployeeBloc, EmployeeState>(
                    builder: (context, es) {
                      final items = es.employees
                          .where((e) => e.isActive)
                          .map(
                            (e) => PickerItem<int>(
                              e.id,
                              e.designation.isEmpty
                                  ? e.name
                                  : '${e.name}  (${e.designation})',
                            ),
                          )
                          .toList();
                      return PickerField<int>(
                        label: es.status == UsersStatus.loading
                            ? 'Assign to (loading...)'
                            : 'Assign to',
                        items: items,
                        value: _assignee,
                        errorText: _assigneeError ?? err['assigned_to'],
                        onChanged: (v) => setState(() {
                          _assignee = v;
                          _assigneeError = null;
                        }),
                      );
                    },
                  ),
                  PickerField<String>(
                    label: 'Priority',
                    items: const [
                      PickerItem('low', 'Low'),
                      PickerItem('medium', 'Medium'),
                      PickerItem('high', 'High'),
                    ],
                    value: _priority,
                    errorText: err['priority'],
                    onChanged: (v) => setState(() => _priority = v ?? 'medium'),
                  ),
                  DateField(
                    label: 'Due date (optional)',
                    value: _due,
                    errorText: err['due_date'],
                    onChanged: (d) => setState(() => _due = d),
                  ),
                  const SizedBox(height: 8),
                  SubmitButton(
                    label: 'Assign task',
                    loading: state.saving,
                    onPressed: _submit,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
