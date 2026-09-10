import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';
import 'theme_repository.dart';

class StcApp extends ConsumerWidget {
  const StcApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(themePaletteProvider);
    return MaterialApp.router(
      title: 'STC App',
      // One explicit palette (not a light/dark pair) - each preset fixes
      // its own brightness (Dark, Light), chosen deliberately via the
      // Settings picker rather than following the OS's light/dark toggle.
      // themeMode pinned to `system` would otherwise silently swap away
      // from the user's pick.
      theme: buildThemeFromPalette(palette),
      themeMode: ThemeMode.light,
      routerConfig: buildRouter(ref),
    );
  }
}
