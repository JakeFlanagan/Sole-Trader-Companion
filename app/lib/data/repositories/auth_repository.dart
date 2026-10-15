import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/jwt.dart';
import '../local/token_storage.dart';
import '../remote/api_config.dart';
import '../remote/api_exception.dart';
import '../remote/auth_api.dart';
import '../sync/sync_gate.dart';
import 'items_repository.dart' show appDatabaseProvider;

sealed class AuthState {
  const AuthState();
}

class AuthStateUnauthenticated extends AuthState {
  const AuthStateUnauthenticated();
}

class AuthStateAuthenticated extends AuthState {
  const AuthStateAuthenticated({required this.accountKey, this.username});

  /// The signed-in account's stable local cache-partition key (its backend
  /// user id, stringified) - see `jwt.dart`'s `accountKeyFromAccessToken`
  /// and `AppDatabase.forAccount`. Empty when it couldn't be recovered from
  /// the stored access token (malformed/corrupted data) - callers fall
  /// back to the single shared local file every account used before this
  /// feature existed, rather than failing the session outright.
  final String accountKey;

  /// Display name for greetings (e.g. the drawer's "Welcome, ..." line).
  /// Null when it couldn't be recovered from the stored access token.
  final String? username;
}

final authApiProvider = Provider<AuthApi>((ref) {
  return DioAuthApi(Dio(BaseOptions(baseUrl: ref.watch(baseUrlProvider))));
});

final tokenStorageProvider = Provider<TokenStorage>((ref) => SecureTokenStorage());

class AuthRepository extends AsyncNotifier<AuthState> {
  AuthApi get _api => ref.read(authApiProvider);
  TokenStorage get _storage => ref.read(tokenStorageProvider);

  @override
  Future<AuthState> build() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null) return const AuthStateUnauthenticated();
    final accessToken = await _storage.readAccessToken();
    return AuthStateAuthenticated(
      accountKey: accountKeyFromAccessToken(accessToken),
      username: usernameFromAccessToken(accessToken),
    );
  }

  Future<void> register({required String username, required String password, String? email}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final tokens = await _api.register(username: username, password: password, email: email);
      await _storage.saveTokens(accessToken: tokens.accessToken, refreshToken: tokens.refreshToken);
      return AuthStateAuthenticated(accountKey: accountKeyFromAccessToken(tokens.accessToken), username: username);
    });
  }

  Future<void> login({required String username, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final tokens = await _api.login(username: username, password: password);
      await _storage.saveTokens(accessToken: tokens.accessToken, refreshToken: tokens.refreshToken);
      return AuthStateAuthenticated(accountKey: accountKeyFromAccessToken(tokens.accessToken), username: username);
    });
  }

  /// Best-effort: the local session is cleared and the caller is signed out
  /// even if the server-side logout call fails (e.g. offline, or the
  /// refresh token already expired) - there's nothing useful to retry, and
  /// staying "logged in" locally after the user asked to log out would be
  /// worse than a refresh token that just expires on its own server-side.
  Future<void> logout() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken != null) {
      try {
        await _api.logout(refreshToken: refreshToken);
      } on ApiException {
        // ignored - see docstring above
      }
    }
    // Wait for every sync/pull started under the still-current account to
    // finish before actually ending the session - otherwise one still in
    // flight could send its request after a *different* account logs in
    // next, carrying that new account's Bearer token instead of this
    // account's (the shared Dio instance always attaches whichever token
    // is in storage when the request is sent - see SyncGate's docstring).
    // Bounded by SyncGate's own timeout, so a stuck request can't block
    // logout indefinitely.
    await ref.read(syncGateProvider).waitForIdle();
    // Remove this account's records from the device. Anything unsynced is
    // lost here, which is why every way of logging out goes through
    // confirmLogout (lib/app/logout_guard.dart) first, and it tells the
    // user how many changes that would be. Best-effort: a failed wipe must
    // not leave someone unable to log out.
    try {
      await ref.read(appDatabaseProvider).wipe();
    } catch (_) {}
    await _storage.clear();
    state = const AsyncData(AuthStateUnauthenticated());
  }

  Future<String> requestPasswordReset({required String username}) {
    return _api.requestPasswordReset(username: username);
  }

  Future<void> confirmPasswordReset({required String token, required String newPassword}) {
    return _api.confirmPasswordReset(token: token, newPassword: newPassword);
  }
}

final authRepositoryProvider = AsyncNotifierProvider<AuthRepository, AuthState>(AuthRepository.new);
