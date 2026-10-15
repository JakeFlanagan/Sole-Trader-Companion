import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../app/widgets/dialogs.dart';
import '../../data/remote/api_config.dart';
import '../../data/repositories/auth_repository.dart';
import '../connection/connection_dialog.dart';

/// Sign-in, and the app's front door for the one rule it enforces: an
/// account that is not an administrator is told so here, plainly, rather
/// than being let into a console where every screen fails with 403.
///
/// No "create account" and no "forgot password" link, both deliberate.
/// Registration through this console would create an ordinary user, which
/// is not what anyone opening it wants; and password reset needs SMTP,
/// which is optional in this backend and unconfigured on plenty of
/// installs - an admin who has lost their own password recovers it the way
/// the README describes, not from a link that silently does nothing.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    await ref.read(authRepositoryProvider.notifier).signIn(
          username: _username.text.trim(),
          password: _password.text,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    final state = ref.read(authRepositoryProvider);
    if (state.hasError) {
      showResult(context, describeError(state.error!), failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final baseUrl = ref.watch(baseUrlProvider);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'STC',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 30,
                        letterSpacing: 2,
                        color: colors.accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: colors.redDim,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        'ADMIN',
                        style: TextStyle(
                          fontSize: 13,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                          color: colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Administrator sign-in',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.t2),
                ),
                const SizedBox(height: 28),
                TextField(
                  key: const Key('login-username'),
                  controller: _username,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Username'),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('login-password'),
                  controller: _password,
                  obscureText: true,
                  onSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('login-submit'),
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Sign in'),
                ),
                const SizedBox(height: 20),
                // The address is on the login screen, not hidden behind a
                // menu, because "why is production empty" is nearly always
                // "you are signed in to staging".
                TextButton.icon(
                  key: const Key('login-connection'),
                  onPressed: () => showConnectionDialog(context),
                  icon: const Icon(Icons.settings_outlined, size: 16),
                  label: Text(
                    baseUrl,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.t3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
