import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/api_message.dart';
import '../../../core/ui/progress_mark.dart';
import 'auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_form.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    await context.read<AuthState>().signIn(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.auto_stories_rounded, size: 52),
                    const SizedBox(height: 16),
                    Text(
                      'Reading Shelf',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Explore books, then save what you want to read.',
                    ),
                    const SizedBox(height: 24),
                    ..._fields(auth.loading),
                    if (auth.error case final error?)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          apiMessage(error),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: auth.loading ? null : _signIn,
                      child: auth.loading
                          ? const ProgressMark()
                          : const Text('Sign in'),
                    ),
                    const SizedBox(height: 8),
                    const Text('Demo · reader@example.com / read1234'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(bool busy) => [
    TextFormField(
      controller: _email,
      enabled: !busy,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Email'),
      validator: (value) =>
          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter a valid email',
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _password,
      enabled: !busy,
      obscureText: true,
      textInputAction: TextInputAction.done,
      decoration: const InputDecoration(labelText: 'Password'),
      validator: (value) =>
          (value?.length ?? 0) < 6 ? 'Use at least six characters' : null,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      onFieldSubmitted: (_) => _signIn(),
    ),
  ];
}
