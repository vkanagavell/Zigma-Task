import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../widgets/common.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _id.dispose();
    _pass.dispose();
    super.dispose();
  }

  // same rules as the PHP login.php
  String? _validateId(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Email or mobile number is required';
    if (RegExp(r'^[0-9]+$').hasMatch(s)) {
      return s.length == 10 ? null : 'Mobile number must be 10 digits';
    }
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(s)) {
      return 'Enter a valid email or 10 digit mobile number';
    }
    return null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      AuthLoginRequested(loginId: _id.text.trim(), password: _pass.text),
    );
  }

  void _fill(String id, String pass) {
    setState(() {
      _id.text = id;
      _pass.text = pass;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  return Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.groups_2_rounded,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Zigma',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Sign in to manage your team, tasks and leave',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 28),
                        if (state.errorMessage != null &&
                            state.fieldErrors.isEmpty)
                          Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withAlpha(25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    state.errorMessage!,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        AppField(
                          controller: _id,
                          label: 'Email or mobile number',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: _validateId,
                          errorText: state.fieldErrors['login_id'],
                        ),
                        AppField(
                          controller: _pass,
                          label: 'Password',
                          obscure: _hide,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Password is required'
                              : null,
                          errorText: state.fieldErrors['password'],
                          suffix: IconButton(
                            icon: Icon(
                              _hide ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: () => setState(() => _hide = !_hide),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SubmitButton(
                          label: 'Sign in',
                          loading: state.loading,
                          onPressed: _submit,
                        ),
                     /*   const SizedBox(height: 28),
                        const Text(
                          'Demo accounts (tap to fill)',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black45, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          children: [
                            ActionChip(
                              label: const Text('Super Admin'),
                              onPressed: () =>
                                  _fill('admin@gmail.com', 'Admin@123'),
                            ),
                            ActionChip(
                              label: const Text('Manager'),
                              onPressed: () =>
                                  _fill('manager@gmail.com', 'Manager@123'),
                            ),
                            ActionChip(
                              label: const Text('Employee'),
                              onPressed: () =>
                                  _fill('employee@gmail.com', 'Employee@123'),
                            ),
                          ],
                        ),*/
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
