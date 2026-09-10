import 'package:flutter/material.dart';

import '../../data/remote/api_exception.dart';
import '../theme.dart';

/// Confirmation and input dialogs, plus the one place results and failures
/// are reported back to the operator.
///
/// Two levels of confirmation, deliberately different:
///
///   [confirmAction] is a normal are-you-sure, for things that can be
///   undone (disabling an account, ending its sessions).
///
///   [confirmByTyping] makes you type the account's own name, for the two
///   actions nothing can walk back: deleting an account, and deleting the
///   files it left behind. The friction is the feature. Both of those are
///   one click away from a row that looks almost exactly like every other
///   row, and the usual OK/Cancel is dismissed by reflex.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
        TextButton(
          key: const Key('confirm-action'),
          onPressed: () => Navigator.of(context).pop(true),
          style: destructive
              ? TextButton.styleFrom(foregroundColor: appColorsOf(context).red)
              : null,
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}

Future<bool> confirmByTyping(
  BuildContext context, {
  required String title,
  required String message,
  required String phrase,
  String confirmLabel = 'Delete',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => _ConfirmByTypingDialog(
      title: title,
      message: message,
      phrase: phrase,
      confirmLabel: confirmLabel,
    ),
  );
  return result == true;
}

/// A [StatefulWidget] rather than a `StatefulBuilder` holding a controller
/// created by the calling function. That version disposed its controller
/// the moment `showDialog` returned, while the dialog was still animating
/// out and still rebuilding the field it belonged to - "A
/// TextEditingController was used after being disposed", every time,
/// caught by this file's widget tests. Owning the controller in a State is
/// what ties its lifetime to the widget that actually uses it.
class _ConfirmByTypingDialog extends StatefulWidget {
  const _ConfirmByTypingDialog({
    required this.title,
    required this.message,
    required this.phrase,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String phrase;
  final String confirmLabel;

  @override
  State<_ConfirmByTypingDialog> createState() => _ConfirmByTypingDialogState();
}

class _ConfirmByTypingDialogState extends State<_ConfirmByTypingDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final matches = _controller.text.trim() == widget.phrase;
    return AlertDialog(
      title: Text(widget.title),
      content: _DialogBody(
        children: [
          Text(widget.message),
          const SizedBox(height: 14),
          Text('Type ${widget.phrase} to confirm.', style: TextStyle(color: colors.t2, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(
            key: const Key('confirm-phrase-field'),
            controller: _controller,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Confirmation'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
        TextButton(
          key: const Key('confirm-typed'),
          onPressed: matches ? () => Navigator.of(context).pop(true) : null,
          style: TextButton.styleFrom(foregroundColor: colors.red),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Asks for a new password, and returns null if the operator backs out.
/// Enforces the backend's own eight-character minimum here as well, so a
/// too-short password is caught before it costs a round trip.
Future<String?> promptForNewPassword(BuildContext context, {required String username}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _NewPasswordDialog(username: username),
  );
}

class _NewPasswordDialog extends StatefulWidget {
  const _NewPasswordDialog({required this.username});

  final String username;

  @override
  State<_NewPasswordDialog> createState() => _NewPasswordDialogState();
}

class _NewPasswordDialogState extends State<_NewPasswordDialog> {
  final _controller = TextEditingController();

  static const _minimumLength = 8;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final value = _controller.text;
    final longEnough = value.length >= _minimumLength;
    return AlertDialog(
      title: Text('Reset password for ${widget.username}'),
      content: _DialogBody(
        children: [
          Text(
            'Every session on this account ends immediately, and any lockout '
            'is cleared. You will need to tell them the new password '
            'yourself - nothing is emailed.',
            style: TextStyle(color: colors.t2, fontSize: 12),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('new-password-field'),
            controller: _controller,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'New password',
              errorText: value.isEmpty || longEnough
                  ? null
                  : 'At least $_minimumLength characters',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        TextButton(
          key: const Key('reset-password-confirm'),
          onPressed: longEnough ? () => Navigator.of(context).pop(value) : null,
          child: const Text('Reset password'),
        ),
      ],
    );
  }
}

/// Dialog content that stays a sensible width on a wide window and
/// scrolls rather than overflowing on a short one. Every dialog here
/// carries a paragraph explaining what is about to happen, and a message
/// that gets clipped is a warning nobody reads.
class _DialogBody extends StatelessWidget {
  const _DialogBody({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

/// Report an outcome. Failures carry the backend's own wording, which is
/// usually the actual instruction ("That user still exists - delete the
/// account first") rather than a generic apology.
void showResult(BuildContext context, String message, {bool failed = false}) {
  final colors = appColorsOf(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: failed ? colors.red : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
}

String describeError(Object error) {
  if (error is ApiException) return error.message;
  return 'Could not reach the server.';
}
