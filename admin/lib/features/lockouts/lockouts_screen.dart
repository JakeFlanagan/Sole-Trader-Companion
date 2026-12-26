import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/admin_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/theme.dart';
import '../../app/widgets/async_section.dart';
import '../../app/widgets/dialogs.dart';
import '../../data/remote/admin_models.dart';
import '../../data/repositories/admin_repository.dart';

/// Who cannot currently sign in, and the button that lets them.
///
/// The backend locks a USERNAME, not an account, after repeated failures -
/// so a name here need not belong to anyone real. That is the interesting
/// case rather than an edge case: a list of usernames nobody owns, all
/// locked out at once, is what credential stuffing looks like from the
/// inside, and it is the one thing this screen shows that no other screen
/// can.
class LockoutsScreen extends ConsumerWidget {
  const LockoutsScreen({super.key});

  Future<void> _clear(BuildContext context, WidgetRef ref, Lockout lockout) async {
    final confirmed = await confirmAction(
      context,
      title: 'Clear the lockout on ${lockout.username}?',
      message: 'They can try to sign in again immediately, and the failure '
          'count starts from zero. Do this when you know who is behind the '
          'failed attempts - clearing a lockout that is doing its job hands '
          'the attempts back to whoever was making them.',
      confirmLabel: 'Clear lockout',
    );
    if (!confirmed) return;
    try {
      await ref.read(lockoutsRepositoryProvider.notifier).clear(lockout.username);
      if (!context.mounted) return;
      showResult(context, 'Lockout cleared for ${lockout.username}.');
    } catch (error) {
      if (!context.mounted) return;
      showResult(context, describeError(error), failed: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lockouts = ref.watch(lockoutsRepositoryProvider);
    final colors = appColorsOf(context);

    return AdminScaffold(
      title: 'Lockouts',
      actions: [
        IconButton(
          key: const Key('lockouts-refresh'),
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh',
          onPressed: () => ref.read(lockoutsRepositoryProvider.notifier).refresh(),
        ),
      ],
      body: AsyncSection<List<Lockout>>(
        value: lockouts,
        onRetry: () => ref.read(lockoutsRepositoryProvider.notifier).refresh(),
        builder: (context, rows) {
          if (rows.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_open_outlined, size: 28, color: colors.green),
                  const SizedBox(height: 10),
                  Text('Nobody is locked out.', style: TextStyle(color: colors.t2)),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final lockout = rows[index];
              final until = parseUtcTimestamp(lockout.lockedUntil);
              return ListTile(
                key: Key('lockout-${lockout.username}'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                leading: Icon(Icons.lock_clock_outlined, color: colors.amber),
                title: Text(lockout.username, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                  'Unlocks ${formatTimeUntil(until)}  ·  ${formatTimestamp(lockout.lockedUntil)}',
                  style: TextStyle(fontSize: 12, color: colors.t3),
                ),
                trailing: OutlinedButton(
                  key: Key('lockout-clear-${lockout.username}'),
                  onPressed: () => _clear(context, ref, lockout),
                  child: const Text('Clear'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
