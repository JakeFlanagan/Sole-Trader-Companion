import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/local/server_config_storage.dart';
import '../../data/remote/api_config.dart';

typedef HealthCheckFn = Future<bool> Function(String baseUrl);

/// Pings `<baseUrl>/health` - the backend's unauthenticated liveness probe
/// - with a short timeout. Builds its own throwaway [Dio] rather than
/// using the app's client: the whole point is to test an address that is
/// not the app's base URL yet.
Future<bool> defaultHealthCheck(String baseUrl) async {
  try {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ));
    final response = await dio.get<dynamic>('/health');
    return response.statusCode == 200;
  } catch (_) {
    return false;
  }
}

final healthCheckProvider = Provider<HealthCheckFn>((ref) => defaultHealthCheck);
final serverConfigStorageProvider =
    Provider<ServerConfigStorage>((ref) => SecureServerConfigStorage());

/// Points the console at a different backend.
///
/// Kept in this app rather than hardcoding one address because the same
/// build is the only sensible way to administer a staging box, a local
/// checkout, and production - and getting those confused is exactly the
/// mistake worth guarding against, which is why the current address is
/// always one click away in the sidebar rather than buried in a settings
/// screen.
Future<void> showConnectionDialog(BuildContext context) {
  return showDialog<void>(context: context, builder: (context) => const _ConnectionDialog());
}

class _ConnectionDialog extends ConsumerStatefulWidget {
  const _ConnectionDialog();

  @override
  ConsumerState<_ConnectionDialog> createState() => _ConnectionDialogState();
}

class _ConnectionDialogState extends ConsumerState<_ConnectionDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: ref.read(baseUrlProvider));
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final url = _controller.text.trim().replaceAll(RegExp(r'/+$'), '');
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
    if (!reachable) {
      setState(() {
        _checking = false;
        _error = 'No STC backend answered at that address.';
      });
      return;
    }
    await ref.read(serverConfigStorageProvider).saveBaseUrl(url);
    if (!mounted) return;
    ref.read(baseUrlProvider.notifier).state = url;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return AlertDialog(
      title: const Text('Server address'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'The API root, including /api/v1.',
            style: TextStyle(color: colors.t2, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('connection-url-field'),
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Base URL',
              errorText: _error,
              hintText: 'https://db.example.com/api/v1',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        TextButton(
          key: const Key('connection-save'),
          onPressed: _checking ? null : _save,
          child: _checking
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Test and save'),
        ),
      ],
    );
  }
}
