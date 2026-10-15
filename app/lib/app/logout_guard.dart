import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/expenses_repository.dart';
import '../data/repositories/items_repository.dart';
import '../data/repositories/templates_repository.dart';

/// Runs before anything that logs out, since logging out wipes this
/// account's records from the device.
///
/// First it tries to push queued changes from every database, each one to
/// the database it was made in. Then, if any change still hasn't reached
/// the server (offline, or a conflict waiting to be resolved), it says how
/// many and makes the user confirm losing them. Nothing unsynced is ever
/// deleted without being told.
///
/// With [alwaysAsk] false the dialog only appears when something would be
/// lost; otherwise it returns true straight away.
Future<bool> confirmLogout(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  required String confirmLabel,
  Key? confirmKey,
  bool alwaysAsk = true,
}) async {
  for (final engine in [
    ref.read(itemsRepositoryProvider).engine,
    ref.read(expensesRepositoryProvider).engine,
    ref.read(templatesRepositoryProvider).engine,
  ]) {
    try {
      await engine.drainAllDatabases().timeout(const Duration(seconds: 15));
    } catch (_) {
      // Offline or the server is unreachable: whatever didn't go is
      // counted below and the user is warned.
    }
  }
  final unsent = await ref.read(appDatabaseProvider).syncOutboxDao.unsentCount();
  if (!alwaysAsk && unsent == 0) return true;
  if (!context.mounted) return false;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          if (unsent > 0) ...[
            const SizedBox(height: 12),
            Text(
              key: const Key('logout-unsynced-warning'),
              unsent == 1
                  ? "1 change hasn't reached the server yet, so this will delete it from this device. "
                        'Reconnect and try again if you want to keep it.'
                  : "$unsent changes haven't reached the server yet, so this will delete them from this device. "
                        'Reconnect and try again if you want to keep them.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: confirmKey,
          onPressed: () => Navigator.of(context).pop(true),
          style: unsent > 0 ? TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error) : null,
          child: Text(unsent > 0 ? '$confirmLabel and delete' : confirmLabel),
        ),
      ],
    ),
  );
  return confirmed == true;
}
