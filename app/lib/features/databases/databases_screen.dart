import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_scaffold.dart';
import '../../app/widgets/divided_list.dart';
import '../../app/widgets/panel_card.dart';
import '../../app/widgets/responsive.dart';
import '../../data/remote/api_exception.dart';
import '../../data/remote/selected_database.dart';
import '../../data/repositories/databases_repository.dart';
import '../../util/native_file_writer.dart' as native_file_writer;

/// Mirrors `fSize` in `stc-old-frontend/static/js/format.js`.
String _formatSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
}

class DatabasesScreen extends ConsumerWidget {
  const DatabasesScreen({super.key});

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _CreateDatabaseDialog(),
    );
    if (name != null && name.isNotEmpty) {
      await ref.read(databasesRepositoryProvider.notifier).create(name: name);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete database?'),
        content: Text(
          'This permanently deletes "$name". This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('databases-delete-confirm-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(databasesRepositoryProvider.notifier).delete(name: name);
    }
  }

  /// The "Backup now" menu entry - mirrors `settingsBackup` in
  /// `stc-old-frontend/static/js/settings.js`.
  Future<void> _backupNow(BuildContext context, WidgetRef ref) async {
    final file = await ref.read(databasesRepositoryProvider.notifier).backup();
    if (file == null || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Backup created: $file')));
  }

  Future<void> _confirmRestore(
    BuildContext context,
    WidgetRef ref,
    String file,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restore backup?'),
        content: Text(
          'This overwrites the active database with "$file". '
          'A safety snapshot of the current state is taken automatically first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('databases-restore-confirm-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(databasesRepositoryProvider.notifier)
          .restoreBackup(file: file);
    }
  }

  Future<void> _confirmDeleteBackup(
    BuildContext context,
    WidgetRef ref,
    String file,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete backup?'),
        content: Text('This permanently deletes "$file".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('databases-delete-backup-confirm-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(databasesRepositoryProvider.notifier)
          .deleteBackup(file: file);
    }
  }

  /// The "Export database" menu entry - mirrors `exportDatabase` in
  /// `stc-old-frontend/static/js/databases.js`, updated for the current
  /// backend's password-encrypted `POST /databases/export` (the old
  /// endpoint sent an unencrypted file via a plain navigation; this one
  /// needs a password prompt and an explicit save-file dialog instead).
  Future<void> _exportDatabase(BuildContext context, WidgetRef ref) async {
    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _PasswordPromptDialog(
        title: 'Export database',
        description:
            "Choose a password to encrypt the export with - you'll need it "
            'to import this file elsewhere.',
        confirmLabel: 'Export',
      ),
    );
    if (password == null) return;

    List<int> bytes;
    try {
      bytes = await ref
          .read(databasesRepositoryProvider.notifier)
          .exportDatabase(password: password);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }

    // The export request carries this tab's database header, so the file
    // must be named after that, not after the server's active marker -
    // otherwise a tab that has switched writes out one database under
    // another's name, which is a nasty thing to discover at restore time.
    final exported = ref.read(effectiveDatabaseProvider);
    final fileName = '${exported.isEmpty ? 'database' : exported}.db.enc';
    // On web, passing `bytes` makes file_picker trigger the browser
    // download directly - it returns no writable path there. On native
    // platforms it just opens the save dialog and we write the file
    // ourselves below.
    final path = await FilePicker.saveFile(
      dialogTitle: 'Save database export',
      fileName: fileName,
      type: FileType.any,
      bytes: Uint8List.fromList(bytes),
    );
    if (!context.mounted) return;
    if (kIsWeb) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Exported $fileName')));
      return;
    }
    if (path == null) return;
    await native_file_writer.writeBytesToPath(path, bytes);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Exported to $path')));
  }

  /// The "Import database" menu entry - the counterpart to
  /// [_exportDatabase], bringing a previously-exported `.db.enc` file back
  /// in as a new database (see `POST /databases/import`). Not present in
  /// the old frontend at all - this whole encrypted export/import flow is
  /// newer than it.
  Future<void> _importDatabase(BuildContext context, WidgetRef ref) async {
    final picked = await FilePicker.pickFiles(withData: true);
    final file = picked?.files.single;
    final bytes = file?.bytes;
    if (bytes == null) return;

    if (!context.mounted) return;
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => const _ImportDatabaseDialog(),
    );
    if (result == null) return;
    final (name, password) = result;

    await ref
        .read(databasesRepositoryProvider.notifier)
        .importDatabase(
          bytes: bytes,
          filename: file!.name,
          name: name,
          password: password,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Once the list has loaded once, Riverpod's AsyncError.copyWithPrevious
    // keeps `state.value` non-null on every later error too, so the
    // data-driven rendering below can never again show the error-only
    // branch. A failed create()/switchTo()/delete() after that first load
    // would otherwise produce no feedback at all - surface it as a SnackBar
    // instead, without disturbing the still-valid list underneath.
    ref.listen<AsyncValue<DatabasesState>>(databasesRepositoryProvider, (
      previous,
      next,
    ) {
      if (next.hasError && next.hasValue) {
        final error = next.error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is ApiException ? error.message : 'Something went wrong.',
            ),
          ),
        );
      }
    });

    final state = ref.watch(databasesRepositoryProvider);
    final data = state.value;
    // Which database THIS tab is on. Deliberately not data.active, which
    // is the server's per-user marker and is shared by every tab the
    // account has open: a tab that has made its own choice would otherwise
    // tick whichever database some other tab switched to last, while every
    // screen under it read a different one. data.active still has a job -
    // it is what a NEW tab starts on - but it is not what this screen is
    // reporting.
    final currentDatabase = ref.watch(effectiveDatabaseProvider);
    final error = state.hasError ? state.error : null;
    final isLoading = state.isLoading && data == null;

    Widget body;
    if (isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null && data == null) {
      body = Center(
        child: Text(
          error is ApiException ? error.message : 'Something went wrong.',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );
    } else if (data == null || data.databases.isEmpty) {
      body = const Center(
        child: Text('No databases yet. Create one to get started.'),
      );
    } else {
      body = BoundedContent(
        width: ContentWidth.narrow,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PanelCard(
              title: 'Databases',
              flushList: true,
              child: Column(
                children: [
                  ...dividedList([
                    for (final name in data.databases)
                      ListTile(
                        key: Key('databases-item-$name'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                        ),
                        title: Text(name),
                        selected: name == currentDatabase,
                        trailing: name == currentDatabase
                            ? const Icon(
                                Icons.check_circle,
                                key: Key('databases-active-indicator'),
                              )
                            : IconButton(
                                key: Key('databases-delete-$name'),
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () =>
                                    _confirmDelete(context, ref, name),
                              ),
                        onTap: name == currentDatabase
                            ? null
                            : () => ref
                                  .read(databasesRepositoryProvider.notifier)
                                  .switchTo(name: name),
                      ),
                  ]),
                  if (currentDatabase.isNotEmpty) ...[
                    const Divider(height: 1),
                    ExpansionTile(
                      key: const Key('databases-backups-section'),
                      title: Text('Backups (${data.backups.length})'),
                      children: [
                        if (data.backups.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text('No backups yet.'),
                          )
                        else
                          ...dividedList([
                            for (final backup in data.backups)
                              ListTile(
                                key: Key('databases-backup-${backup.file}'),
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                title: Text(backup.modified),
                                subtitle: Text(_formatSize(backup.size)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextButton(
                                      key: Key(
                                        'databases-restore-${backup.file}',
                                      ),
                                      onPressed: () => _confirmRestore(
                                        context,
                                        ref,
                                        backup.file,
                                      ),
                                      child: const Text('Restore'),
                                    ),
                                    IconButton(
                                      key: Key(
                                        'databases-delete-backup-${backup.file}',
                                      ),
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _confirmDeleteBackup(
                                        context,
                                        ref,
                                        backup.file,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ]),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return AppScaffold(
      actions: [
        PopupMenuButton<String>(
          key: const Key('databases-menu-button'),
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'backup':
                _backupNow(context, ref);
              case 'export':
                _exportDatabase(context, ref);
              case 'import':
                _importDatabase(context, ref);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              key: const Key('databases-menu-backup'),
              value: 'backup',
              enabled: currentDatabase.isNotEmpty,
              child: const Text('Backup now'),
            ),
            PopupMenuItem(
              key: const Key('databases-menu-export'),
              value: 'export',
              enabled: currentDatabase.isNotEmpty,
              child: const Text('Export database'),
            ),
            const PopupMenuItem(
              key: Key('databases-menu-import'),
              value: 'import',
              child: Text('Import database'),
            ),
          ],
        ),
      ],
      floatingActionButton: FloatingActionButton(
        key: const Key('databases-create-button'),
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: body,
    );
  }
}

/// The "New database" dialog's content, as its own [StatefulWidget] so the
/// name field's [TextEditingController] is disposed exactly when this
/// widget is - i.e. once the dialog route's exit transition actually
/// finishes, not the moment [showDialog] resolves (which happens *before*
/// the exit animation is done, while the route is still building this
/// widget for the reverse transition).
class _CreateDatabaseDialog extends StatefulWidget {
  const _CreateDatabaseDialog();

  @override
  State<_CreateDatabaseDialog> createState() => _CreateDatabaseDialogState();
}

class _CreateDatabaseDialogState extends State<_CreateDatabaseDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New database'),
      content: TextField(
        key: const Key('databases-create-name-field'),
        controller: _controller,
        decoration: const InputDecoration(labelText: 'Name'),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('databases-create-confirm-button'),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Create'),
        ),
      ],
    );
  }
}

/// Backend's own minimum (see `MIN_EXPORT_PASSWORD_LENGTH` in
/// `blueprints/databases.py`) - checked client-side too so a too-short
/// password fails fast instead of round-tripping to the server first.
const _minExportPasswordLength = 8;

/// A single password prompt, used by both export (encrypt with this
/// password) and - via [_ImportDatabaseDialog] - import (decrypt with it).
class _PasswordPromptDialog extends StatefulWidget {
  const _PasswordPromptDialog({
    required this.title,
    required this.description,
    required this.confirmLabel,
  });

  final String title;
  final String description;
  final String confirmLabel;

  @override
  State<_PasswordPromptDialog> createState() => _PasswordPromptDialogState();
}

class _PasswordPromptDialogState extends State<_PasswordPromptDialog> {
  final _controller = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.length < _minExportPasswordLength) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.description),
          const SizedBox(height: 12),
          TextField(
            key: const Key('databases-password-field'),
            controller: _controller,
            obscureText: true,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Password',
              errorText: _showError
                  ? 'Must be at least $_minExportPasswordLength characters'
                  : null,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('databases-password-confirm-button'),
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// The "Import database" dialog's name + password fields - collected
/// together (rather than reusing [_PasswordPromptDialog]) because import
/// needs both before the upload can even start (see
/// `DatabasesScreen._importDatabase`, which picks the file first).
class _ImportDatabaseDialog extends StatefulWidget {
  const _ImportDatabaseDialog();

  @override
  State<_ImportDatabaseDialog> createState() => _ImportDatabaseDialogState();
}

class _ImportDatabaseDialogState extends State<_ImportDatabaseDialog> {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _passwordError;

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_passwordController.text.length < _minExportPasswordLength) {
      setState(
        () => _passwordError =
            'Must be at least $_minExportPasswordLength characters',
      );
      return;
    }
    Navigator.of(
      context,
    ).pop((_nameController.text, _passwordController.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import database'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('databases-import-name-field'),
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'New database name'),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('databases-import-password-field'),
            controller: _passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              errorText: _passwordError,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('databases-import-confirm-button'),
          onPressed: _submit,
          child: const Text('Import'),
        ),
      ],
    );
  }
}
