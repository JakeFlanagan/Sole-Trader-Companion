import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class ServerConfigStorage {
  Future<void> saveBaseUrl(String url);
  Future<String?> readBaseUrl();
}

class SecureServerConfigStorage implements ServerConfigStorage {
  SecureServerConfigStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _baseUrlKey = 'stc_admin_server_base_url';

  @override
  Future<void> saveBaseUrl(String url) => _storage.write(key: _baseUrlKey, value: url);

  @override
  Future<String?> readBaseUrl() => _storage.read(key: _baseUrlKey);
}
