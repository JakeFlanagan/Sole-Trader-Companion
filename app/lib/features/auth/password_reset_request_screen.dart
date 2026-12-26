import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/remote/api_exception.dart';
import '../../data/repositories/auth_repository.dart';

import 'auth_shell.dart';

class PasswordResetRequestScreen extends ConsumerStatefulWidget {
  const PasswordResetRequestScreen({super.key});

  @override
  ConsumerState<PasswordResetRequestScreen> createState() => _PasswordResetRequestScreenState();
}

class _PasswordResetRequestScreenState extends ConsumerState<PasswordResetRequestScreen> {
  final _usernameController = TextEditingController();
  String? _resultMessage;
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final message = await ref
          .read(authRepositoryProvider.notifier)
          .requestPasswordReset(username: _usernameController.text);
      setState(() => _resultMessage = message);
    } catch (e) {
      setState(() => _errorMessage = e is ApiException ? e.message : 'Something went wrong.');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Reset password',
      children: [
        TextField(
          key: const Key('reset-request-username-field'),
          controller: _usernameController,
          decoration: const InputDecoration(labelText: 'Username'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        if (_resultMessage != null) Text(_resultMessage!),
        if (_errorMessage != null)
          Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 16),
        // Its own width, centred, rather than stretched across the card.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 160),
            child: FilledButton(
              key: const Key('reset-request-submit-button'),
              onPressed: (_usernameController.text.isEmpty || _isSubmitting) ? null : _submit,
              child: const Text('Send reset link'),
            ),
          ),
        ),
        TextButton(
          key: const Key('reset-request-back-to-login-link'),
          onPressed: () => context.go('/login'),
          child: const Text('Back to login'),
        ),
      ],
    );
  }
}
