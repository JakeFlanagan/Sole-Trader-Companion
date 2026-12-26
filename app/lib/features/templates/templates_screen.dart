import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_scaffold.dart';
import '../../app/widgets/divided_list.dart';
import '../../app/widgets/panel_card.dart';
import '../../app/widgets/responsive.dart';
import '../../app/widgets/sync_status_dot.dart';
import '../../data/repositories/templates_repository.dart';
import '../../domain/listing_template.dart';

class TemplatesScreen extends ConsumerStatefulWidget {
  const TemplatesScreen({super.key});

  @override
  ConsumerState<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends ConsumerState<TemplatesScreen> {
  @override
  void initState() {
    super.initState();
    _syncOnOpen();
  }

  Future<void> _syncOnOpen() async {
    final repo = ref.read(templatesRepositoryProvider);
    try {
      await repo.syncNow();
      await repo.pullFromServer();
    } catch (e) {
      debugPrint('Templates sync-on-open failed: $e');
    }
  }

  Future<void> _openForm({ListingTemplate? existing}) async {
    final result = await showDialog<_TemplateFormResult>(
      context: context,
      builder: (_) => _TemplateFormDialog(existing: existing),
    );
    if (result == null) return;
    final repo = ref.read(templatesRepositoryProvider);
    if (existing == null) {
      await repo.createTemplate(
        ListingTemplate(
          localId: 0,
          serverId: null,
          databaseName: '',
          version: 1,
          syncStatus: 'pending',
          category: result.category,
          text: result.text,
          deletedAt: '',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    } else {
      await repo.updateTemplate(
        existing.copyWith(category: result.category, text: result.text),
      );
    }
    await repo.syncNow();
  }

  Future<void> _confirmDelete(ListingTemplate template) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete template?'),
        content: Text('This permanently deletes "${template.category}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = ref.read(templatesRepositoryProvider);
    await repo.deleteTemplate(template.localId);
    await repo.syncNow();
  }

  Future<void> _copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Copied to clipboard.')));
  }

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(templatesListProvider);

    return AppScaffold(
      floatingActionButton: FloatingActionButton(
        key: const Key('templates-add-button'),
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: templatesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (templates) {
          if (templates.isEmpty) {
            return const Center(child: Text('No templates yet.'));
          }
          return BoundedContent(
            width: ContentWidth.narrow,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PanelCard(
                  title: 'Templates',
                  flushList: true,
                  child: Column(
                    children: dividedList([
                      for (final template in templates)
                        ListTile(
                          key: Key('templates-item-${template.localId}'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                          ),
                          title: Text(template.category),
                          subtitle: Text(
                            template.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SyncStatusDot(
                                key: Key(
                                  'templates-sync-status-${template.localId}',
                                ),
                                status: template.syncStatus,
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                key: Key('templates-copy-${template.localId}'),
                                icon: const Icon(Icons.copy_outlined),
                                tooltip: 'Copy text',
                                onPressed: () => _copyText(template.text),
                              ),
                              IconButton(
                                key: Key('templates-edit-${template.localId}'),
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _openForm(existing: template),
                              ),
                              IconButton(
                                key: Key(
                                  'templates-delete-${template.localId}',
                                ),
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _confirmDelete(template),
                              ),
                            ],
                          ),
                        ),
                    ]),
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

class _TemplateFormResult {
  const _TemplateFormResult({required this.category, required this.text});
  final String category;
  final String text;
}

class _TemplateFormDialog extends StatefulWidget {
  const _TemplateFormDialog({this.existing});
  final ListingTemplate? existing;

  @override
  State<_TemplateFormDialog> createState() => _TemplateFormDialogState();
}

class _TemplateFormDialogState extends State<_TemplateFormDialog> {
  late final _categoryController = TextEditingController(
    text: widget.existing?.category ?? '',
  );
  late final _textController = TextEditingController(
    text: widget.existing?.text ?? '',
  );

  @override
  void dispose() {
    _categoryController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _save() {
    final category = _categoryController.text.trim();
    final text = _textController.text.trim();
    if (category.isEmpty || text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category and text are required')),
      );
      return;
    }
    Navigator.of(
      context,
    ).pop(_TemplateFormResult(category: category, text: text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add template' : 'Edit template'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('template-category-field'),
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'e.g. Retro Gaming',
              ),
              autofocus: true,
            ),
            TextField(
              key: const Key('template-text-field'),
              controller: _textController,
              decoration: const InputDecoration(labelText: 'Template text'),
              maxLines: 5,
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
          key: const Key('template-save-button'),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
