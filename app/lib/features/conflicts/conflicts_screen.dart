import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_scaffold.dart';
import '../../app/widgets/responsive.dart';
import '../../data/repositories/conflicts_repository.dart';
import '../../domain/sync_conflict.dart';

class ConflictsScreen extends ConsumerWidget {
  const ConflictsScreen({super.key});

  Future<void> _resolveField(
    BuildContext context,
    WidgetRef ref,
    SyncConflictItem conflict,
  ) async {
    final chosen = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _FieldByFieldDialog(conflict: conflict),
    );
    if (chosen == null) return;
    await ref
        .read(conflictsRepositoryProvider)
        .resolveFieldByField(conflict, chosen);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conflictsAsync = ref.watch(conflictsListProvider);

    return AppScaffold(
      body: conflictsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (conflicts) {
          if (conflicts.isEmpty) {
            return const Center(
              child: Text('No sync conflicts. Everything is up to date.'),
            );
          }
          return BoundedContent(
            width: ContentWidth.narrow,
            child: ListView(
              children: [
                for (final conflict in conflicts)
                  Card(
                    key: Key('conflict-${conflict.id}'),
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${conflict.resourceType} #${conflict.localId}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Edited on this device while a newer version landed on the server.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          for (final field in conflict.differingFields)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      field,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Mine: ${conflict.localPayload[field]}',
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Server: ${conflict.serverPayload[field]}',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: [
                              OutlinedButton(
                                key: Key('conflict-keep-mine-${conflict.id}'),
                                onPressed: () => ref
                                    .read(conflictsRepositoryProvider)
                                    .resolveKeepMine(conflict),
                                child: const Text('Keep mine'),
                              ),
                              OutlinedButton(
                                key: Key('conflict-keep-theirs-${conflict.id}'),
                                onPressed: () => ref
                                    .read(conflictsRepositoryProvider)
                                    .resolveKeepTheirs(conflict),
                                child: const Text('Keep server\'s'),
                              ),
                              FilledButton(
                                key: Key(
                                  'conflict-field-by-field-${conflict.id}',
                                ),
                                onPressed: () =>
                                    _resolveField(context, ref, conflict),
                                child: const Text('Resolve field-by-field'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FieldByFieldDialog extends StatefulWidget {
  const _FieldByFieldDialog({required this.conflict});
  final SyncConflictItem conflict;

  @override
  State<_FieldByFieldDialog> createState() => _FieldByFieldDialogState();
}

class _FieldByFieldDialogState extends State<_FieldByFieldDialog> {
  late final Map<String, bool> _keepMine = {
    for (final field in widget.conflict.differingFields) field: false,
  };

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Resolve field-by-field'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final field in widget.conflict.differingFields)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      field,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    RadioGroup<bool>(
                      groupValue: _keepMine[field],
                      onChanged: (v) =>
                          setState(() => _keepMine[field] = v ?? false),
                      child: Row(
                        children: [
                          Expanded(
                            child: RadioListTile<bool>(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: false,
                              title: Text(
                                'Server: ${widget.conflict.serverPayload[field]}',
                              ),
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<bool>(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: true,
                              title: Text(
                                'Mine: ${widget.conflict.localPayload[field]}',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('field-by-field-confirm-button'),
          onPressed: () {
            final chosen = <String, dynamic>{
              for (final entry in _keepMine.entries)
                if (entry.value)
                  entry.key: widget.conflict.localPayload[entry.key],
            };
            Navigator.of(context).pop(chosen);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
