import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/server_config_storage.dart';
import '../../app/theme.dart';
import '../../data/remote/api_config.dart';
import '../../data/remote/health_check.dart';

final serverConfigStorageProvider = Provider<ServerConfigStorage>((ref) => SecureServerConfigStorage());

const _apiPath = '/api/v1';

/// Turns what someone typed into the full API base URL. A bare domain
/// ("stc.example.com") gets https:// in front and /api/v1 after; an
/// explicit scheme (http://localhost:5000 for local testing) is kept; a
/// pasted full URL that already ends in /api/v1 is left as it is.
String serverUrlFromInput(String input) {
  var text = input.trim();
  while (text.endsWith('/')) {
    text = text.substring(0, text.length - 1);
  }
  if (text.isEmpty) return '';
  if (!text.contains('://')) text = 'https://$text';
  final uri = Uri.tryParse(text);
  if (uri == null) return text;
  if (uri.path.isEmpty || uri.path == '/') return '$text$_apiPath';
  return text;
}

/// The inverse, for showing a saved URL: the usual https + /api/v1 shape
/// collapses to just the host (and port, if any), anything unusual is shown
/// in full so nothing about it is hidden.
String serverInputFromUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host.isEmpty) return url;
  if (uri.scheme == 'https' && uri.path == _apiPath && !uri.hasQuery) {
    return uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;
  }
  return url;
}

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
    _controller = TextEditingController(text: serverInputFromUrl(ref.read(baseUrlProvider)));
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
    final url = serverUrlFromInput(_controller.text);
    if (url.isEmpty) {
      setState(() => _error = 'Enter a server address.');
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
    final url = serverUrlFromInput(_controller.text);
    if (url.isEmpty) return;
    await _persist(url);
  }

  @override
  Widget build(BuildContext context) {
    final t2 = appColorsOf(context).t2;
    // Hidden once a scheme is typed, so a pasted "http://..." never reads
    // as "https://http://...".
    final showScheme = !_controller.text.contains('://');
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (showScheme) ...[
                        Text('https://', style: TextStyle(fontSize: 16, color: t2)),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Semantics(
                          label: 'Server domain',
                          child: TextField(
                            key: const Key('connection-url-field'),
                            controller: _controller,
                            decoration: const InputDecoration(hintText: 'your database domain'),
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            autofocus: true,
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) => _checking ? null : _onTestAndSave(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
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
                  ),
                ],
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                key: const Key('connection-close-button'),
                icon: const Icon(Icons.close),
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
