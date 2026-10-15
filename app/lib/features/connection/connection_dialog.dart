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
    final colors = appColorsOf(context);
    // Hidden once a scheme is typed, so a pasted "http://..." never reads
    // as "https://http://...".
    final showScheme = !_controller.text.contains('://');

    final field = Semantics(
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
    );
    final saveButton = FilledButton(
      key: const Key('connection-test-save-button'),
      onPressed: _checking ? null : _onTestAndSave,
      child: _checking
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : const Text('Test & Save'),
    );
    final input = Row(
      children: [
        if (showScheme) ...[
          Text('https://', style: TextStyle(fontSize: 16, color: colors.t2)),
          const SizedBox(width: 8),
        ],
        Expanded(child: field),
      ],
    );

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        // Clip.none so the close button can hang off the corner.
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Database Connection URL', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  // Button beside the box where there's room, under it on a
                  // narrow phone so the box isn't squeezed to nothing.
                  LayoutBuilder(
                    builder: (context, constraints) => constraints.maxWidth >= 380
                        ? Row(
                            children: [
                              Expanded(child: input),
                              const SizedBox(width: 12),
                              saveButton,
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [input, const SizedBox(height: 12), saveButton],
                          ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                        ),
                        TextButton(
                          key: const Key('connection-save-anyway-button'),
                          onPressed: _checking ? null : _onSaveAnyway,
                          child: const Text('Save anyway'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              top: -10,
              right: -10,
              child: Tooltip(
                message: 'Close',
                child: Material(
                  color: colors.accent,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    key: const Key('connection-close-button'),
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(false),
                    child: const SizedBox(
                      width: 28,
                      height: 28,
                      child: Icon(Icons.close, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
