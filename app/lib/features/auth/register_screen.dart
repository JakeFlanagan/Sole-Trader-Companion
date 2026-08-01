import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/remote/api_exception.dart';
import '../../data/repositories/auth_repository.dart';
import '../connection/connection_dialog.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  bool get _canSubmit => _usernameController.text.isNotEmpty && _passwordController.text.isNotEmpty;

  Future<void> _submit() async {
    final email = _emailController.text.isEmpty ? null : _emailController.text;
    await ref.read(authRepositoryProvider.notifier).register(
          username: _usernameController.text,
          password: _passwordController.text,
          email: email,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authRepositoryProvider);
    final isLoading = authState.isLoading;
    final error = authState.hasError ? authState.error : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create account'),
        actions: [
          IconButton(
            key: const Key('register-connection-gear-button'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Server connection',
            onPressed: () => showConnectionDialog(context, ref),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('register-username-field'),
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('register-password-field'),
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password (min 8 characters)'),
              obscureText: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('register-email-field'),
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email (optional, for password reset)'),
            ),
            const SizedBox(height: 24),
            if (error != null) ...[
              Text(
                error is ApiException ? error.message : 'Something went wrong.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 16),
            ],
            FilledButton(
              key: const Key('register-submit-button'),
              onPressed: (!_canSubmit || isLoading) ? null : _submit,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create account'),
            ),
            TextButton(
              key: const Key('register-login-link'),
              onPressed: () => context.go('/login'),
              child: const Text('Already have an account? Log in'),
            ),
          ],
        ),
      ),
    );
  }
}
