import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'palette.dart';
import 'router.dart';
import 'theme.dart';

/// Which palette the console uses. No theme picker and no stored
/// preference, unlike the user-facing app: this follows the operating
/// system, and that is the whole feature. One less thing in a tool whose
/// job is to be legible at 2am.
class StcAdminApp extends ConsumerStatefulWidget {
  const StcAdminApp({super.key});

  @override
  ConsumerState<StcAdminApp> createState() => _StcAdminAppState();
}

class _StcAdminAppState extends ConsumerState<StcAdminApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'STC Admin',
      debugShowCheckedModeBanner: false,
      theme: buildThemeFromPalette(creamPalette),
      darkTheme: buildThemeFromPalette(darkPalette),
      routerConfig: buildRouter(ref),
    );
  }
}
