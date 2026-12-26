import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/token_storage.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('readAccessToken and readRefreshToken return null before anything is saved', () async {
    final storage = SecureTokenStorage();
    expect(await storage.readAccessToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
  });

  test('saveTokens persists both tokens, readable afterward', () async {
    final storage = SecureTokenStorage();
    await storage.saveTokens(accessToken: 'access-1', refreshToken: 'refresh-1');

    expect(await storage.readAccessToken(), 'access-1');
    expect(await storage.readRefreshToken(), 'refresh-1');
  });

  test('saveTokens overwrites a previous pair', () async {
    final storage = SecureTokenStorage();
    await storage.saveTokens(accessToken: 'access-1', refreshToken: 'refresh-1');
    await storage.saveTokens(accessToken: 'access-2', refreshToken: 'refresh-2');

    expect(await storage.readAccessToken(), 'access-2');
    expect(await storage.readRefreshToken(), 'refresh-2');
  });

  test('clear removes both tokens', () async {
    final storage = SecureTokenStorage();
    await storage.saveTokens(accessToken: 'access-1', refreshToken: 'refresh-1');
    await storage.clear();

    expect(await storage.readAccessToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
  });
}
