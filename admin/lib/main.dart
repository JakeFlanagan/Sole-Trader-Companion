import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'data/local/server_config_storage.dart';
import 'data/remote/api_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read before the first frame rather than inside a provider, so no
  // screen can fire a request at the compiled-in default and then have the
  // base URL change underneath it.
  final storedBaseUrl = await SecureServerConfigStorage().readBaseUrl();

  runApp(
    ProviderScope(
      overrides: [
        if (storedBaseUrl != null) baseUrlProvider.overrideWith((ref) => storedBaseUrl),
      ],
      child: const StcAdminApp(),
    ),
  );
}
