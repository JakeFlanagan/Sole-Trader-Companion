import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/remote/api_exception.dart';
import '../../data/remote/api_config.dart';
import '../../data/repositories/auth_repository.dart';
import '../connection/connection_dialog.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _canSubmit => _usernameController.text.isNotEmpty && _passwordController.text.isNotEmpty;

  Future<void> _submit() async {
    await ref.read(authRepositoryProvider.notifier).login(
          username: _usernameController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authRepositoryProvider);
    final isLoading = authState.isLoading;
    final error = authState.hasError ? authState.error : null;
    final baseUrl = ref.watch(baseUrlProvider);
    final host = Uri.tryParse(baseUrl)?.host ?? baseUrl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log in'),
        actions: [
          IconButton(
            key: const Key('login-connection-gear-button'),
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
              key: const Key('login-username-field'),
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('login-password-field'),
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              onChanged: (_) => setState(() {}),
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
              key: const Key('login-submit-button'),
              onPressed: (!_canSubmit || isLoading) ? null : _submit,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Log in'),
            ),
            TextButton(
              key: const Key('login-register-link'),
              onPressed: () => context.go('/register'),
              child: const Text('Create an account'),
            ),
            TextButton(
              key: const Key('login-forgot-password-link'),
              onPressed: () => context.go('/password-reset/request'),
              child: const Text('Forgot password?'),
            ),
            const SizedBox(height: 8),
            Text(
              key: const Key('login-connection-footer'),
              'Connected to $host',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
