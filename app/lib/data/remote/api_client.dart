import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/token_storage.dart';
import '../repositories/auth_repository.dart';
import '../sync/sync_gate.dart';
import 'api_config.dart';
import 'api_exception.dart';
import 'auth_api.dart';

/// Attaches the current access token to every request, and on a 401,
/// refreshes it (single-flight - concurrent 401s share one refresh call,
/// see this file's plan task for why a plain [Interceptor] rather than
/// [QueuedInterceptor] is what actually achieves that) and retries the
/// original request once. If the refresh itself fails (refresh token
/// expired/invalid/already used), the local session is cleared and
/// [onUnrecoverableRefreshFailure] is called - production wiring
/// ([apiClientProvider] below) uses that to invalidate
/// [authRepositoryProvider], which the router already reacts to.
///
/// Deliberately does not depend on AuthRepository directly (only on
/// AuthApi/TokenStorage, same as AuthRepository itself does) - avoids a
/// dependency cycle, since AuthRepository could in principle end up
/// depending on an authenticated Dio instance itself one day.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.tokenStorage,
    required this.authApi,
    required this.onUnrecoverableRefreshFailure,
  });

  final Dio dio;
  final TokenStorage tokenStorage;
  final AuthApi authApi;
  final Future<void> Function() onUnrecoverableRefreshFailure;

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
      final response = await dio.fetch(retryOptions);
      handler.resolve(response);
    } catch (_) {
      await tokenStorage.clear();
      await onUnrecoverableRefreshFailure();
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
      await tokenStorage.saveTokens(accessToken: tokens.accessToken, refreshToken: tokens.refreshToken);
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
      onUnrecoverableRefreshFailure: () async {
        // Same reasoning as AuthRepository.logout's own waitForIdle call:
        // give anything still mid-sync under the now-expired session a
        // chance to finish before this account's identity is dropped and
        // a different one can log in on the same device.
        await ref.read(syncGateProvider).waitForIdle();
        ref.invalidate(authRepositoryProvider);
      },
    ),
  );
  return dio;
});
