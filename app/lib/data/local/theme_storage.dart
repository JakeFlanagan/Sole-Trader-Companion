import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the user's chosen color-preset key ('blue' | 'cream' | 'dracula'
/// - see app/palette.dart) - mirrors ServerConfigStorage's shape/rationale:
/// a display preference for this device, not business data, so it isn't
/// per-database Settings.
abstract class ThemeStorage {
  Future<void> savePaletteKey(String key);
  Future<String?> readPaletteKey();
}

class SecureThemeStorage implements ThemeStorage {
  SecureThemeStorage([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _paletteKeyKey = 'stc_theme_palette_key';

  @override
  Future<void> savePaletteKey(String key) => _storage.write(key: _paletteKeyKey, value: key);

  @override
  Future<String?> readPaletteKey() => _storage.read(key: _paletteKeyKey);
}
