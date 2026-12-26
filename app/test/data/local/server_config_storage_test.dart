import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/server_config_storage.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('readBaseUrl returns null before anything is saved', () async {
    final storage = SecureServerConfigStorage();
    expect(await storage.readBaseUrl(), isNull);
  });

  test('saveBaseUrl persists the URL, readable afterward', () async {
    final storage = SecureServerConfigStorage();
    await storage.saveBaseUrl('https://api.example.com/api/v1');

    expect(await storage.readBaseUrl(), 'https://api.example.com/api/v1');
  });

  test('saveBaseUrl overwrites a previously saved URL', () async {
    final storage = SecureServerConfigStorage();
    await storage.saveBaseUrl('https://old.example.com/api/v1');
    await storage.saveBaseUrl('https://new.example.com/api/v1');

    expect(await storage.readBaseUrl(), 'https://new.example.com/api/v1');
  });
}
