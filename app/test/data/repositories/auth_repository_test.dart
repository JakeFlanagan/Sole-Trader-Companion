import 'package:drift/native.dart';
import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/auth_api.dart';
import 'package:stc_frontend_flutter/data/local/token_storage.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';
import 'package:stc_frontend_flutter/data/sync/sync_gate.dart';

/// Same shape as auth_middleware.py's generate_access_token - see
/// jwt_test.dart for the decoder this round-trips against.
String _fakeJwt({required int userId}) {
  String segment(Object data) => base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
  return '${segment({
        'alg': 'HS256',
      })}.${segment({
        'user_id': userId,
      })}.signature';
}

class FakeAuthApi implements AuthApi {
  TokenPair? nextTokenPair;
  ApiException? nextError;
  String? nextMessage;
  final List<String> calls = [];
  final List<Map<String, String?>> callArgs = [];

  @override
  Future<TokenPair> register({required String username, required String password, String? email}) async {
    calls.add('register');
    callArgs.add({'username': username, 'password': password, 'email': email});
    if (nextError != null) throw nextError!;
    return nextTokenPair!;
  }

  @override
  Future<TokenPair> login({required String username, required String password}) async {
    calls.add('login');
    callArgs.add({'username': username, 'password': password});
    if (nextError != null) throw nextError!;
    return nextTokenPair!;
  }

  @override
  Future<TokenPair> refresh({required String refreshToken}) async {
    calls.add('refresh');
    if (nextError != null) throw nextError!;
    return nextTokenPair!;
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    calls.add('logout');
    callArgs.add({'refreshToken': refreshToken});
    if (nextError != null) throw nextError!;
  }

  @override
  Future<String> requestPasswordReset({required String username}) async {
    calls.add('requestPasswordReset');
    if (nextError != null) throw nextError!;
    return nextMessage!;
  }

  @override
  Future<void> confirmPasswordReset({required String token, required String newPassword}) async {
    calls.add('confirmPasswordReset');
    if (nextError != null) throw nextError!;
  }
}

class FakeTokenStorage implements TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

void main() {
  late FakeAuthApi fakeApi;
  late FakeTokenStorage fakeStorage;
  late ProviderContainer container;
  late AppDatabase db;

  setUp(() {
    fakeApi = FakeAuthApi();
    fakeStorage = FakeTokenStorage();
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(overrides: [
      authApiProvider.overrideWithValue(fakeApi),
      tokenStorageProvider.overrideWithValue(fakeStorage),
      // logout() wipes the local database, so give it one that isn't on disk.
      appDatabaseProvider.overrideWithValue(db),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('logout() removes this account\'s records from the device', () async {
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: 1,
      opType: 'create',
      payload: '{}',
      createdAt: '2026-10-15 00:00:00',
    ));
    expect(await db.syncOutboxDao.unsentCount(), 1);

    await container.read(authRepositoryProvider.notifier).logout();

    expect(await db.syncOutboxDao.unsentCount(), 0);
    expect(await db.select(db.syncOutboxEntries).get(), isEmpty);
  });

  test('build() starts Unauthenticated when no refresh token is stored', () async {
    final state = await container.read(authRepositoryProvider.future);
    expect(state, isA<AuthStateUnauthenticated>());
  });

  test('build() starts Authenticated when a refresh token is already stored (session restore)', () async {
    await fakeStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final state = await container.read(authRepositoryProvider.future);
    expect(state, isA<AuthStateAuthenticated>());
  });

  test('build() decodes accountKey from the stored access token (session restore)', () async {
    await fakeStorage.saveTokens(accessToken: _fakeJwt(userId: 42), refreshToken: 'r');
    final state = await container.read(authRepositoryProvider.future);
    expect((state as AuthStateAuthenticated).accountKey, '42');
  });

  test('build() falls back to an empty accountKey for a malformed stored access token', () async {
    await fakeStorage.saveTokens(accessToken: 'not-a-jwt', refreshToken: 'r');
    final state = await container.read(authRepositoryProvider.future);
    expect((state as AuthStateAuthenticated).accountKey, '');
  });

  test('login() saves tokens and transitions to Authenticated', () async {
    fakeApi.nextTokenPair = const TokenPair(accessToken: 'a1', refreshToken: 'r1');
    await container.read(authRepositoryProvider.future); // let build() settle first

    await container.read(authRepositoryProvider.notifier).login(username: 'alice', password: 'password123');

    final state = container.read(authRepositoryProvider);
    expect(state.value, isA<AuthStateAuthenticated>());
    expect(await fakeStorage.readAccessToken(), 'a1');
    expect(await fakeStorage.readRefreshToken(), 'r1');
    expect(fakeApi.calls, contains('login'));
  });

  test('login() decodes accountKey from the freshly-issued access token', () async {
    fakeApi.nextTokenPair = TokenPair(accessToken: _fakeJwt(userId: 7), refreshToken: 'r1');
    await container.read(authRepositoryProvider.future);

    await container.read(authRepositoryProvider.notifier).login(username: 'jake', password: 'password123');

    final state = container.read(authRepositoryProvider).value;
    expect((state as AuthStateAuthenticated).accountKey, '7');
  });

  test('two different accounts logging in sequentially get different accountKeys', () async {
    await container.read(authRepositoryProvider.future);

    fakeApi.nextTokenPair = TokenPair(accessToken: _fakeJwt(userId: 1), refreshToken: 'r-admin');
    await container.read(authRepositoryProvider.notifier).login(username: 'admin', password: 'password123');
    final adminKey = (container.read(authRepositoryProvider).value as AuthStateAuthenticated).accountKey;

    await container.read(authRepositoryProvider.notifier).logout();

    fakeApi.nextTokenPair = TokenPair(accessToken: _fakeJwt(userId: 2), refreshToken: 'r-jake');
    await container.read(authRepositoryProvider.notifier).login(username: 'jake', password: 'password123');
    final jakeKey = (container.read(authRepositoryProvider).value as AuthStateAuthenticated).accountKey;

    expect(adminKey, '1');
    expect(jakeKey, '2');
    expect(adminKey, isNot(jakeKey));
  });

  test('login() failure leaves state as AsyncError, does not save tokens', () async {
    fakeApi.nextError = const ApiException('invalid username or password', statusCode: 401);
    await container.read(authRepositoryProvider.future);

    await container.read(authRepositoryProvider.notifier).login(username: 'alice', password: 'wrong');

    final state = container.read(authRepositoryProvider);
    expect(state.hasError, isTrue);
    expect(await fakeStorage.readAccessToken(), isNull);
  });

  test('register() saves tokens and transitions to Authenticated', () async {
    fakeApi.nextTokenPair = const TokenPair(accessToken: 'a2', refreshToken: 'r2');
    await container.read(authRepositoryProvider.future);

    await container.read(authRepositoryProvider.notifier).register(username: 'bob', password: 'password123');

    final state = container.read(authRepositoryProvider);
    expect(state.value, isA<AuthStateAuthenticated>());
    expect(fakeApi.callArgs.single['email'], isNull);
  });

  test('logout() calls the API with the stored refresh token, clears storage, transitions to Unauthenticated', () async {
    await fakeStorage.saveTokens(accessToken: 'a', refreshToken: 'r-to-kill');
    await container.read(authRepositoryProvider.future);

    await container.read(authRepositoryProvider.notifier).logout();

    expect(fakeApi.calls, contains('logout'));
    expect(fakeApi.callArgs.single['refreshToken'], 'r-to-kill');
    expect(await fakeStorage.readRefreshToken(), isNull);
    final state = container.read(authRepositoryProvider);
    expect(state.value, isA<AuthStateUnauthenticated>());
  });

  test('logout() still clears local session even if the API call fails (best-effort)', () async {
    await fakeStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    fakeApi.nextError = const ApiException('invalid or expired refresh token', statusCode: 401);
    await container.read(authRepositoryProvider.future);

    await container.read(authRepositoryProvider.notifier).logout();

    expect(await fakeStorage.readRefreshToken(), isNull);
    final state = container.read(authRepositoryProvider);
    expect(state.value, isA<AuthStateUnauthenticated>());
  });

  test('logout() waits for an in-flight sync operation to finish before ending the session', () async {
    await fakeStorage.saveTokens(accessToken: 'a', refreshToken: 'r-to-kill');
    await container.read(authRepositoryProvider.future);

    final gate = container.read(syncGateProvider);
    final completer = Completer<void>();
    unawaited(gate.track(() => completer.future));

    final logoutFuture = container.read(authRepositoryProvider.notifier).logout();

    // The tracked operation hasn't finished yet - logout must still be
    // waiting on it (see SyncGate's docstring for why: it's what stops a
    // lagging sync from sending its request under a *different* account's
    // token after that account logs in next).
    await Future<void>.delayed(Duration.zero);
    expect(container.read(authRepositoryProvider).value, isA<AuthStateAuthenticated>());
    expect(await fakeStorage.readRefreshToken(), 'r-to-kill');

    completer.complete();
    await logoutFuture;

    expect(container.read(authRepositoryProvider).value, isA<AuthStateUnauthenticated>());
    expect(await fakeStorage.readRefreshToken(), isNull);
  });

  test('logout() with no stored session is a no-op that still ends Unauthenticated', () async {
    await container.read(authRepositoryProvider.future);

    await container.read(authRepositoryProvider.notifier).logout();

    expect(fakeApi.calls, isNot(contains('logout')));
    final state = container.read(authRepositoryProvider);
    expect(state.value, isA<AuthStateUnauthenticated>());
  });

  test('requestPasswordReset() returns the backend message without changing auth state', () async {
    fakeApi.nextMessage = 'if an account with that username has an email on file, a reset link has been sent';
    await container.read(authRepositoryProvider.future);

    final message = await container.read(authRepositoryProvider.notifier).requestPasswordReset(username: 'alice');

    expect(message, 'if an account with that username has an email on file, a reset link has been sent');
    expect(container.read(authRepositoryProvider).value, isA<AuthStateUnauthenticated>());
  });
}
