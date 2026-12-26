import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/theme_repository.dart';
import 'data/local/server_config_storage.dart';
import 'data/local/theme_storage.dart';
import 'data/remote/api_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storedBaseUrl = await SecureServerConfigStorage().readBaseUrl();
  final storedPaletteKey = await SecureThemeStorage().readPaletteKey();

  runApp(
    ProviderScope(
      overrides: [
        if (storedBaseUrl != null) baseUrlProvider.overrideWith((ref) => storedBaseUrl),
        if (storedPaletteKey != null) themePaletteKeyProvider.overrideWith((ref) => storedPaletteKey),
      ],
      child: const StcApp(),
    ),
  );
}
