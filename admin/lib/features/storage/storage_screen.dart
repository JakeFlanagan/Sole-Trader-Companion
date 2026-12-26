import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/admin_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/theme.dart';
import '../../app/widgets/async_section.dart';
import '../../app/widgets/panel_card.dart';
import '../../app/widgets/stat_tile.dart';
import '../../app/widgets/dialogs.dart';
import '../../data/remote/admin_models.dart';
import '../../data/repositories/admin_repository.dart';

/// What is actually on disk, grouped by whose it is.
///
/// Two things live here that exist nowhere else in the product. The
/// on-demand backup is the thing to press before doing anything
/// irreversible to an account you do not own - it lands in that user's own
/// encrypted backups, which means the admin taking it cannot read it, on
/// purpose. And the orphan list is the only view of the directories
/// deleting an account leaves behind; without it they accumulate where
/// only `ls` on the server would ever find them.
class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key});

  Future<void> _backup(
    BuildContext context,
    WidgetRef ref,
    StorageAccount account,
    StoredDatabase database,
  ) async {
    final confirmed = await confirmAction(
      context,
      title: 'Back up ${database.name}?',
      message: 'Writes an encrypted snapshot into ${account.username}\'s own '
          'backups, where they can restore it themselves. It is encrypted '
          'with the server key, so you will not be able to read it.',
      confirmLabel: 'Back up',
    );
    if (!confirmed) return;
    try {
      final file = await ref.read(storageRepositoryProvider.notifier).backup(
            userId: account.id,
            name: database.name,
          );
      if (!context.mounted) return;
      showResult(context, 'Backed up as $file.');
    } catch (error) {
      if (!context.mounted) return;
      showResult(context, describeError(error), failed: true);
    }
  }

  Future<void> _deleteOrphan(BuildContext context, WidgetRef ref, OrphanDirectory orphan) async {
    final confirmed = await confirmByTyping(
      context,
      title: 'Delete the files of user ${orphan.userId}?',
      message: '${plural(orphan.databaseCount, 'database')} and every backup '
          'inside, ${formatBytes(orphan.totalBytes)} in total. This cannot be '
          'undone and nothing is moved aside first.\n\n'
          'The account itself is already gone; these are the files it left '
          'behind. Leaving them costs only disk.',
      phrase: '${orphan.userId}',
      confirmLabel: 'Delete files',
    );
    if (!confirmed || !context.mounted) return;
    try {
      final freed = await ref.read(storageRepositoryProvider.notifier).deleteOrphan(orphan.userId);
      if (!context.mounted) return;
      showResult(context, 'Freed ${formatBytes(freed)}.');
    } catch (error) {
      if (!context.mounted) return;
      showResult(context, describeError(error), failed: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(storageRepositoryProvider);

    return AdminScaffold(
      title: 'Storage',
      actions: [
        IconButton(
          key: const Key('storage-refresh'),
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh',
          onPressed: () => ref.read(storageRepositoryProvider.notifier).refresh(),
        ),
      ],
      body: AsyncSection<StorageInventory>(
        value: storage,
        onRetry: () => ref.read(storageRepositoryProvider.notifier).refresh(),
        builder: (context, inventory) {
          final totals = inventory.totals;
          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              StatGrid(
                tiles: [
                  StatTile(
                    label: 'Databases',
                    value: '${totals.databaseCount}',
                    detail: formatBytes(totals.databaseBytes),
                    icon: Icons.storage_outlined,
                  ),
                  StatTile(
                    label: 'Backups',
                    value: '${totals.backupCount}',
                    detail: formatBytes(totals.backupBytes),
                    icon: Icons.inventory_2_outlined,
                  ),
                  StatTile(
                    label: 'Orphaned',
                    value: '${inventory.orphans.length}',
                    detail: formatBytes(totals.orphanBytes),
                    tone: inventory.orphans.isEmpty ? StatTone.good : StatTone.warning,
                    icon: Icons.folder_delete_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (inventory.orphans.isNotEmpty) ...[
                _OrphanPanel(
                  orphans: inventory.orphans,
                  onDelete: (orphan) => _deleteOrphan(context, ref, orphan),
                ),
                const SizedBox(height: 14),
              ],
              if (inventory.legacyFiles.isNotEmpty) ...[
                _LegacyPanel(files: inventory.legacyFiles),
                const SizedBox(height: 14),
              ],
              PanelCard(
                title: 'By account',
                flushList: true,
                child: Column(
                  children: [
                    for (final account in inventory.accounts)
                      _AccountTile(
                        account: account,
                        onBackup: (database) => _backup(context, ref, account, database),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.account, required this.onBackup});

  final StorageAccount account;
  final void Function(StoredDatabase) onBackup;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return ExpansionTile(
      key: Key('storage-account-${account.id}'),
      tilePadding: const EdgeInsets.symmetric(horizontal: 14),
      title: Row(
        children: [
          Flexible(
            child: Text(
              account.username,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          Text('#${account.id}', style: TextStyle(fontSize: 12, color: colors.t3)),
        ],
      ),
      subtitle: Text(
        account.databases.isEmpty
            ? 'no databases yet'
            : '${plural(account.databases.length, 'database')}  ·  '
                '${plural(account.backupCount, 'backup')}  ·  '
                '${formatBytes(account.totalBytes)}',
        style: TextStyle(fontSize: 12, color: colors.t3),
      ),
      children: [
        if (account.databases.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 14, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Nothing on disk. The account exists but has never created a database.',
                style: TextStyle(fontSize: 12, color: colors.t3),
              ),
            ),
          ),
        for (final database in account.databases)
          ListTile(
            key: Key('storage-db-${account.id}-${database.name}'),
            contentPadding: const EdgeInsets.fromLTRB(28, 0, 8, 0),
            title: Row(
              children: [
                Flexible(child: Text(database.name, overflow: TextOverflow.ellipsis)),
                if (database.active) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: colors.greenDim,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'active',
                      style: TextStyle(fontSize: 10, color: colors.green),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Text(
              '${formatBytes(database.sizeBytes)}  ·  changed ${formatTimestamp(database.modified)}  ·  '
              '${database.backupCount == 0 ? 'no backups' : '${plural(database.backupCount, 'backup')}, '
                  'latest ${formatTimestamp(database.latestBackup)}'}',
              style: TextStyle(fontSize: 12, color: colors.t3),
            ),
            trailing: IconButton(
              key: Key('storage-backup-${account.id}-${database.name}'),
              icon: const Icon(Icons.backup_outlined, size: 18),
              tooltip: 'Back up now',
              onPressed: () => onBackup(database),
            ),
          ),
      ],
    );
  }
}

class _OrphanPanel extends StatelessWidget {
  const _OrphanPanel({required this.orphans, required this.onDelete});

  final List<OrphanDirectory> orphans;
  final void Function(OrphanDirectory) onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return PanelCard(
      title: 'Orphaned directories',
      flushList: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: Text(
              'Files belonging to accounts that no longer exist. Deleting an '
              'account never deletes its data, which is what makes deleting '
              'the wrong account recoverable - right up until these are '
              'cleared.',
              style: TextStyle(fontSize: 12, color: colors.t2),
            ),
          ),
          for (final orphan in orphans)
            ListTile(
              key: Key('orphan-${orphan.userId}'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              leading: Icon(Icons.folder_off_outlined, color: colors.amber),
              title: Text('User #${orphan.userId}'),
              subtitle: Text(
                '${plural(orphan.databaseCount, 'database')}  ·  '
                '${formatBytes(orphan.totalBytes)}  ·  '
                'last changed ${formatTimestamp(orphan.modified)}',
                style: TextStyle(fontSize: 12, color: colors.t3),
              ),
              trailing: OutlinedButton(
                key: Key('orphan-delete-${orphan.userId}'),
                onPressed: () => onDelete(orphan),
                style: OutlinedButton.styleFrom(foregroundColor: colors.red),
                child: const Text('Delete'),
              ),
            ),
        ],
      ),
    );
  }
}

class _LegacyPanel extends StatelessWidget {
  const _LegacyPanel({required this.files});

  final List<LegacyFile> files;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return PanelCard(
      title: 'Legacy files',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Flat database files from before per-user isolation. Nothing can '
            'reach them through the API. Moving one into a specific user\'s '
            'directory is a job for the server, not this console.',
            style: TextStyle(fontSize: 12, color: colors.t2),
          ),
          const SizedBox(height: 8),
          for (final file in files)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Icon(Icons.description_outlined, size: 15, color: colors.t3),
                  const SizedBox(width: 8),
                  Expanded(child: Text(file.name)),
                  Text(
                    formatBytes(file.sizeBytes),
                    style: TextStyle(fontSize: 12, color: colors.t3),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
