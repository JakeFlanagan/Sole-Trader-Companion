import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/admin_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/theme.dart';
import '../../app/widgets/async_section.dart';
import '../../app/widgets/panel_card.dart';
import '../../app/widgets/stat_tile.dart';
import '../../data/remote/admin_models.dart';
import '../../data/repositories/admin_repository.dart';

/// The screen this console opens on: the figures worth knowing before
/// touching anything, and a list of the things currently worth touching.
///
/// "Needs attention" is the point of the page. Everything on it is
/// something a person has to decide about - an account somebody disabled
/// and never came back to, files left behind by a deleted account, a
/// password-reset flow that silently does nothing because SMTP was never
/// configured. None of it is an error, which is exactly why none of it
/// would ever surface on its own.
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final system = ref.watch(systemRepositoryProvider);
    final storage = ref.watch(storageRepositoryProvider);

    return AdminScaffold(
      title: 'Overview',
      actions: [
        IconButton(
          key: const Key('overview-refresh'),
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh',
          onPressed: () {
            ref.read(systemRepositoryProvider.notifier).refresh();
            ref.read(storageRepositoryProvider.notifier).refresh();
          },
        ),
      ],
      body: AsyncSection<SystemSnapshot>(
        value: system,
        onRetry: () => ref.read(systemRepositoryProvider.notifier).refresh(),
        builder: (context, snapshot) {
          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              _StatRow(snapshot: snapshot),
              const SizedBox(height: 14),
              _AttentionPanel(snapshot: snapshot, storage: storage.value),
              const SizedBox(height: 14),
              _BackendPanel(snapshot: snapshot),
            ],
          );
        },
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.snapshot});

  final SystemSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final accounts = snapshot.accounts;
    final disk = snapshot.disk;
    final freeFraction = disk.filesystemTotalBytes > 0
        ? disk.filesystemFreeBytes / disk.filesystemTotalBytes
        : 1.0;

    return StatGrid(
      tiles: [
        StatTile(
          label: 'Accounts',
          value: '${accounts.users}',
          detail: accounts.disabledUsers > 0 ? '${accounts.disabledUsers} disabled' : 'none disabled',
          tone: StatTone.neutral,
          icon: Icons.people_outline,
        ),
        StatTile(
          label: 'Administrators',
          value: '${accounts.admins}',
          // One admin account is a single point of failure: lose that
          // password with SMTP unconfigured and the only way back in is
          // editing auth.db on the box.
          detail: accounts.admins == 1 ? 'only one - no spare' : 'of ${accounts.users} accounts',
          tone: accounts.admins == 1 ? StatTone.warning : StatTone.neutral,
          icon: Icons.shield_outlined,
        ),
        StatTile(
          label: 'Sessions',
          value: '${accounts.activeSessions}',
          detail: 'signed-in clients',
          icon: Icons.devices_outlined,
        ),
        StatTile(
          label: 'Locked out',
          value: '${accounts.lockouts}',
          detail: accounts.lockouts > 0 ? 'someone cannot sign in' : 'nobody',
          tone: accounts.lockouts > 0 ? StatTone.warning : StatTone.good,
          icon: Icons.lock_clock_outlined,
        ),
        StatTile(
          label: 'Disk free',
          value: formatBytes(disk.filesystemFreeBytes),
          detail: 'of ${formatBytes(disk.filesystemTotalBytes)}',
          tone: freeFraction < 0.1
              ? StatTone.bad
              : freeFraction < 0.2
                  ? StatTone.warning
                  : StatTone.good,
          icon: Icons.sd_storage_outlined,
        ),
        StatTile(
          label: 'STC data',
          value: formatBytes(disk.dataDirBytes),
          detail: 'databases, backups, auth',
          icon: Icons.folder_outlined,
        ),
      ],
    );
  }
}

class _AttentionItem {
  const _AttentionItem(this.text, this.tone, {this.path});

  final String text;
  final StatTone tone;
  final String? path;
}

class _AttentionPanel extends StatelessWidget {
  const _AttentionPanel({required this.snapshot, required this.storage});

  final SystemSnapshot snapshot;

  /// Null while the storage inventory is still loading or failed - the
  /// panel renders what it has rather than blocking on the slower of two
  /// requests.
  final StorageInventory? storage;

  List<_AttentionItem> _items() {
    final items = <_AttentionItem>[];
    final accounts = snapshot.accounts;
    final config = snapshot.config;

    if (accounts.lockouts > 0) {
      items.add(_AttentionItem(
        '${plural(accounts.lockouts, 'account')} locked out of login',
        StatTone.warning,
        path: '/lockouts',
      ));
    }
    if (accounts.disabledUsers > 0) {
      items.add(_AttentionItem(
        '${plural(accounts.disabledUsers, 'account')} disabled',
        StatTone.neutral,
        path: '/users',
      ));
    }
    if (storage != null && storage!.orphans.isNotEmpty) {
      items.add(_AttentionItem(
        '${plural(storage!.orphans.length, 'orphaned directory', 'orphaned directories')} '
        'left by deleted accounts, ${formatBytes(storage!.totals.orphanBytes)}',
        StatTone.warning,
        path: '/storage',
      ));
    }
    if (storage != null && storage!.legacyFiles.isNotEmpty) {
      items.add(_AttentionItem(
        '${plural(storage!.legacyFiles.length, 'legacy database file')} nothing can reach',
        StatTone.neutral,
        path: '/storage',
      ));
    }
    if (!config.smtpConfigured) {
      items.add(const _AttentionItem(
        'No SMTP configured - password reset by email does nothing. '
        'Reset passwords from the Users screen instead.',
        StatTone.warning,
        path: '/users',
      ));
    }
    if (!config.redisConfigured) {
      items.add(const _AttentionItem(
        'No Redis configured - rate limits are per-worker and only correct '
        'with a single worker.',
        StatTone.warning,
        path: '/system',
      ));
    }
    if (accounts.admins == 1) {
      items.add(const _AttentionItem(
        'Only one administrator account exists. Losing its password means '
        'editing auth.db by hand.',
        StatTone.warning,
      ));
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final items = _items();

    return PanelCard(
      title: 'Needs attention',
      child: items.isEmpty
          ? Row(
              children: [
                Icon(Icons.check_circle_outline, size: 18, color: colors.green),
                const SizedBox(width: 8),
                Text('Nothing to deal with.', style: TextStyle(color: colors.t2)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: InkWell(
                      onTap: item.path == null ? null : () => context.go(item.path!),
                      borderRadius: BorderRadius.circular(6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            item.tone == StatTone.warning
                                ? Icons.warning_amber_outlined
                                : Icons.info_outline,
                            size: 16,
                            color: item.tone == StatTone.warning ? colors.amber : colors.t3,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(item.text)),
                          if (item.path != null)
                            Icon(Icons.chevron_right, size: 16, color: colors.t3),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _BackendPanel extends StatelessWidget {
  const _BackendPanel({required this.snapshot});

  final SystemSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final runtime = snapshot.runtime;
    final colors = appColorsOf(context);
    Widget row(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 140, child: Text(label, style: TextStyle(color: colors.t3))),
            Expanded(child: SelectableText(value)),
          ],
        ),
      );
    }

    return PanelCard(
      title: 'Backend',
      trailing: TextButton(
        key: const Key('overview-see-backend'),
        onPressed: () => context.go('/system'),
        child: const Text('Details'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row('Build', runtime.buildSha),
          row('Worker uptime', formatDuration(runtime.workerUptimeSeconds)),
          row('Data directory', runtime.dataDir),
        ],
      ),
    );
  }
}
