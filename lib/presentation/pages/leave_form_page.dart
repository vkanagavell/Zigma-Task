import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../bloc/leave/leave_bloc.dart';
import '../bloc/leave/leave_event.dart';
import '../bloc/leave/leave_state.dart';
import '../widgets/common.dart';

/// Apply for leave. When the phone is offline, the request is saved in SQFlite
/// and sent to the server later (with a client_uuid, so it is never saved twice).
class LeaveFormPage extends StatefulWidget {
  const LeaveFormPage({super.key});

  @override
  State<LeaveFormPage> createState() => _LeaveFormPageState();
}

class _LeaveFormPageState extends State<LeaveFormPage> {
  final _reason = TextEditingController();
  String _type = 'casual';
  DateTime? _start;
  DateTime? _end;
  String? _startError;
  String? _endError;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    String? se;
    String? ee;
    if (_start == null) se = 'Choose the start date';
    if (_end == null) {
      ee = 'Choose the end date';
    } else if (_start != null && _end!.isBefore(_start!)) {
      ee = 'End date cannot be before the start date';
    }
    setState(() {
      _startError = se;
      _endError = ee;
    });
    if (se != null || ee != null) return;

    context.read<LeaveBloc>().add(
      LeaveApplyRequested(
        params: {
          'leave_type': _type,
          'start_date': toYmd(_start!),
          'end_date': toYmd(_end!),
          'reason': _reason.text.trim(),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LeaveBloc, LeaveState>(
      listenWhen: (p, c) =>
          p.saving && !c.saving && c.notice != null && !c.notice!.isError,
      listener: (context, state) => Navigator.of(context).pop(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Apply for leave')),
        body: BlocBuilder<LeaveBloc, LeaveState>(
          builder: (context, state) {
            final err = state.fieldErrors;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PickerField<String>(
                  label: 'Leave type',
                  items: const [
                    PickerItem('casual', 'Casual'),
                    PickerItem('sick', 'Sick'),
                    PickerItem('annual', 'Annual'),
                    PickerItem('other', 'Other'),
                  ],
                  value: _type,
                  errorText: err['leave_type'],
                  onChanged: (v) => setState(() => _type = v ?? 'casual'),
                ),
                DateField(
                  label: 'Start date',
                  value: _start,
                  errorText: _startError ?? err['start_date'],
                  onChanged: (d) => setState(() {
                    _start = d;
                    _startError = null;
                    if (_end != null && _end!.isBefore(d)) _end = d;
                  }),
                ),
                DateField(
                  label: 'End date',
                  value: _end,
                  firstDate: _start,
                  errorText: _endError ?? err['end_date'],
                  onChanged: (d) => setState(() {
                    _end = d;
                    _endError = null;
                  }),
                ),
                AppField(
                  controller: _reason,
                  label: 'Reason (optional)',
                  maxLines: 3,
                  maxLength: 500,
                  errorText: err['reason'],
                ),
                const SizedBox(height: 4),
                SubmitButton(
                  label: 'Submit request',
                  loading: state.saving,
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No internet? Your request is saved on the phone and '
                  'sent automatically when you are online again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black45, fontSize: 12),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
