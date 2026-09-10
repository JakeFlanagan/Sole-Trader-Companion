import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/jwt.dart';
import '../local/token_storage.dart';
import '../repositories/auth_repository.dart';
import 'api_config.dart';
import 'api_exception.dart';
import 'auth_api.dart';

/// Attaches the current access token to every request and, on a 401,
/// refreshes it once and retries. Concurrent 401s share one refresh call
/// (a plain [Interceptor] holding a single in-flight future, not a
/// [QueuedInterceptor]) - the overview screen fires four requests at once
/// on load, and without this a resumed session would spend four refresh
/// tokens on the first paint, three of which the backend treats as reuse
/// of a rotated-out token and answers by revoking every session the
/// account has.
///
/// It also does one thing the user-facing app's version does not: it
/// checks the ROLE on the refreshed token. Roles are re-read from the
/// database on every refresh (see the backend's `_issue_token_pair`), so
/// an admin whose role is taken away gets an ordinary user token back
/// here, at most one access-token lifetime later. Ending the session at
/// that moment is what turns "this console is for admins" from a claim
/// made once at login into something that stays true.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.tokenStorage,
    required this.authApi,
    required this.onSessionEnded,
  });

  final Dio dio;
  final TokenStorage tokenStorage;
  final AuthApi authApi;
  final Future<void> Function() onSessionEnded;

  Future<TokenPair>? _refreshFuture;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await tokenStorage.readAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final alreadyRetried = err.requestOptions.extra['stc_retried'] == true;
    if (err.response?.statusCode != 401 || alreadyRetried) {
      handler.next(err);
      return;
    }
    try {
      final tokens = await _refresh();
      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      retryOptions.extra = {...retryOptions.extra, 'stc_retried': true};
      handler.resolve(await dio.fetch(retryOptions));
    } catch (_) {
      await tokenStorage.clear();
      await onSessionEnded();
      handler.next(err);
    }
  }

  Future<TokenPair> _refresh() {
    return _refreshFuture ??= _doRefresh();
  }

  Future<TokenPair> _doRefresh() async {
    try {
      final refreshToken = await tokenStorage.readRefreshToken();
      if (refreshToken == null) {
        throw const ApiException('no refresh token available', statusCode: 401);
      }
      final tokens = await authApi.refresh(refreshToken: refreshToken);
      if (roleFromAccessToken(tokens.accessToken) != adminRole) {
        // Not saved. The refreshed pair is valid, and belongs to an
        // account that is no longer an administrator - keeping it would
        // leave a console open that answers 403 to everything.
        throw const ApiException('This account is no longer an administrator.', statusCode: 403);
      }
      await tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return tokens;
    } finally {
      _refreshFuture = null;
    }
  }
}

final apiClientProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(baseUrl: ref.watch(baseUrlProvider)));
  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      tokenStorage: ref.read(tokenStorageProvider),
      authApi: ref.read(authApiProvider),
      onSessionEnded: () async => ref.invalidate(authRepositoryProvider),
    ),
  );
  return dio;
});
