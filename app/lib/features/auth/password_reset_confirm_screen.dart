import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/remote/api_exception.dart';
import '../../data/repositories/auth_repository.dart';

class PasswordResetConfirmScreen extends ConsumerStatefulWidget {
  const PasswordResetConfirmScreen({super.key, required this.token});

  final String token;

  @override
  ConsumerState<PasswordResetConfirmScreen> createState() => _PasswordResetConfirmScreenState();
}

class _PasswordResetConfirmScreenState extends ConsumerState<PasswordResetConfirmScreen> {
  final _passwordController = TextEditingController();
  String? _errorMessage;
  bool _succeeded = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await ref.read(authRepositoryProvider.notifier).confirmPasswordReset(
            token: widget.token,
            newPassword: _passwordController.text,
          );
      setState(() => _succeeded = true);
    } catch (e) {
      setState(() => _errorMessage = e is ApiException ? e.message : 'Something went wrong.');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a new password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_succeeded)
              const Text('Password updated. You can now log in with your new password.')
            else ...[
              TextField(
                key: const Key('reset-confirm-password-field'),
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'New password (min 8 characters)'),
                obscureText: true,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              if (_errorMessage != null)
                Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('reset-confirm-submit-button'),
                onPressed: (_passwordController.text.isEmpty || _isSubmitting) ? null : _submit,
                child: const Text('Update password'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
