import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/jwt.dart';
import '../local/token_storage.dart';
import '../remote/api_exception.dart';
import '../remote/auth_api.dart';

/// The role string the backend puts in an admin's access token, and the
/// only one this console will hold a session for.
const adminRole = 'admin';

sealed class AuthState {
  const AuthState();
}

class AuthStateSignedOut extends AuthState {
  const AuthStateSignedOut();
}

class AuthStateSignedIn extends AuthState {
  const AuthStateSignedIn({required this.username, required this.userId});

  /// Shown in the app bar, so an operator with a personal account and an
  /// admin account can tell at a glance which one is driving.
  final String? username;

  /// Used to grey out the actions the backend refuses on your own account
  /// (disable, delete, admin password reset), rather than offering buttons
  /// that only ever return 400.
  final int? userId;
}

final tokenStorageProvider = Provider<TokenStorage>((ref) => SecureTokenStorage());

/// Owns the session, and enforces the one rule this app exists around: a
/// session here is an *administrator's* session or it is nothing.
///
/// The check is on the role claim in the access token, which is not
/// verified locally (see `jwt.dart`) and is not what protects anything.
/// The backend refuses every `/admin/*` route to a non-admin regardless.
/// What this adds is honesty at the front door: a non-admin who signs in
/// gets told plainly that their account is not an administrator, instead
/// of a working console where all twelve screens fail with 403.
class AuthRepository extends AsyncNotifier<AuthState> {
  AuthApi get _api => ref.read(authApiProvider);
  TokenStorage get _storage => ref.read(tokenStorageProvider);

  @override
  Future<AuthState> build() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null) return const AuthStateSignedOut();
    final accessToken = await _storage.readAccessToken();
    if (roleFromAccessToken(accessToken) != adminRole) {
      // A stored token that is not an admin's should not restore a
      // session. Reachable if the role was revoked while this tab was
      // closed, or if someone hand-edited storage.
      await _storage.clear();
      return const AuthStateSignedOut();
    }
    return AuthStateSignedIn(
      username: usernameFromAccessToken(accessToken),
      userId: userIdFromAccessToken(accessToken),
    );
  }

  Future<void> signIn({required String username, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final tokens = await _api.login(username: username, password: password);
      if (roleFromAccessToken(tokens.accessToken) != adminRole) {
        // The credentials were right; the account simply is not an
        // administrator. Hand the refresh token straight back rather than
        // leaving a live session lying around for a login this app just
        // refused - the tokens are already minted at this point, and the
        // backend has no idea we did not want them.
        try {
          await _api.logout(refreshToken: tokens.refreshToken);
        } on ApiException {
          // Best effort. The token expires on its own either way.
        }
        throw const ApiException(
          'That account is not an administrator. Sign in with an admin account.',
          statusCode: 403,
        );
      }
      await _storage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return AuthStateSignedIn(
        username: usernameFromAccessToken(tokens.accessToken),
        userId: userIdFromAccessToken(tokens.accessToken),
      );
    });
  }

  /// Best-effort: the local session ends even if the server call fails.
  /// Staying signed in locally after someone asked to sign out is worse
  /// than a refresh token that expires on the server's own schedule.
  Future<void> signOut() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken != null) {
      try {
        await _api.logout(refreshToken: refreshToken);
      } on ApiException {
        // See docstring.
      }
    }
    await _storage.clear();
    state = const AsyncData(AuthStateSignedOut());
  }
}

final authRepositoryProvider = AsyncNotifierProvider<AuthRepository, AuthState>(AuthRepository.new);
