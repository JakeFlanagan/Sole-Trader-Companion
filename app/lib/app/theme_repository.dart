import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/theme_storage.dart';
import 'palette.dart';

final themeStorageProvider = Provider<ThemeStorage>((ref) => SecureThemeStorage());

/// The active preset's key. Seeded from [defaultPaletteKey] but overridden
/// at startup (see main.dart) with whatever's in [ThemeStorage], and
/// mutated at runtime by the Settings screen's theme picker - every widget
/// that watches [themePaletteProvider] instead of reading a palette
/// constant directly rebuilds automatically when the user changes it.
final themePaletteKeyProvider = StateProvider<String>((ref) => defaultPaletteKey);

final themePaletteProvider = Provider<AppPalette>((ref) {
  final key = ref.watch(themePaletteKeyProvider);
  return appPalettes[key] ?? appPalettes[defaultPaletteKey]!;
});
