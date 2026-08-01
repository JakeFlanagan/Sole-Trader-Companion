import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/server_config_storage.dart';
import '../../data/remote/api_config.dart';
import '../../data/remote/health_check.dart';

final serverConfigStorageProvider = Provider<ServerConfigStorage>((ref) => SecureServerConfigStorage());

/// Opens a dialog to view/edit the server this app talks to. Returns
/// `true` iff a new URL was saved (callers that need a post-save side
/// effect - Task 10's Settings screen logs the user out - check this).
Future<bool> showConnectionDialog(BuildContext context, WidgetRef ref) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => const ConnectionDialog(),
  );
  return saved ?? false;
}

class ConnectionDialog extends ConsumerStatefulWidget {
  const ConnectionDialog({super.key});

  @override
  ConsumerState<ConnectionDialog> createState() => _ConnectionDialogState();
}

class _ConnectionDialogState extends ConsumerState<ConnectionDialog> {
  late final TextEditingController _controller;
  bool _checking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(baseUrlProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _persist(String url) async {
    await ref.read(serverConfigStorageProvider).saveBaseUrl(url);
    if (!mounted) return;
    ref.read(baseUrlProvider.notifier).state = url;
    Navigator.of(context).pop(true);
  }

  Future<void> _onTestAndSave() async {
    final url = _controller.text.trim();
    if (url.isEmpty) {
      setState(() => _error = 'Enter a server URL.');
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    final reachable = await ref.read(healthCheckProvider)(url);
    if (!mounted) return;
    if (reachable) {
      await _persist(url);
      return;
    }
    setState(() {
      _checking = false;
      _error = 'Could not reach this server.';
    });
  }

  Future<void> _onSaveAnyway() async {
    final url = _controller.text.trim();
    if (url.isEmpty) return;
    await _persist(url);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Server connection'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('connection-url-field'),
            controller: _controller,
            decoration: const InputDecoration(labelText: 'Server URL'),
            autofocus: true,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        if (_error != null)
          TextButton(
            key: const Key('connection-save-anyway-button'),
            onPressed: _checking ? null : _onSaveAnyway,
            child: const Text('Save anyway'),
          ),
        FilledButton(
          key: const Key('connection-test-save-button'),
          onPressed: _checking ? null : _onTestAndSave,
          child: _checking
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Test & Save'),
        ),
      ],
    );
  }
}
