import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_client.dart';
import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/auth_api.dart';

import '../repositories/auth_repository_test.dart' show FakeAuthApi, FakeTokenStorage;

/// A scripted "fake transport", added after [AuthInterceptor] so its
/// onRequest sees the Authorization header AuthInterceptor already
/// attached and can resolve/reject without touching the network - same
/// dio-documented InterceptorsWrapper pattern used in auth_api_test.dart.
InterceptorsWrapper acceptOnlyToken(String Function() validToken) {
  return InterceptorsWrapper(
    onRequest: (options, handler) {
      final header = options.headers['Authorization'] as String?;
      if (header == 'Bearer ${validToken()}') {
        handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'ok': true}));
      } else {
        // The `true` here (callFollowingErrorInterceptor) is required: it's
        // what makes this synthetic 401 actually reach AuthInterceptor's
        // onError, mirroring what dio's real dispatcher does internally for
        // genuine network responses (see DioMixin.fetch's dispatch step,
        // which always rejects with `true`). Without it, dio treats the
        // rejection as final and skips the entire error-interceptor chain.
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response(requestOptions: options, statusCode: 401, data: {'error': 'invalid or expired token'}),
            type: DioExceptionType.badResponse,
          ),
          true,
        );
      }
    },
  );
}

/// An AuthApi whose refresh() doesn't resolve until the test explicitly
/// completes it - makes single-flight-coalescing tests deterministic
/// (assert the call count *before* letting the refresh finish) instead of
/// racy timing-dependent guesses.
class SlowRefreshAuthApi implements AuthApi {
  final Completer<TokenPair> refreshCompleter = Completer<TokenPair>();
  int refreshCallCount = 0;

  @override
  Future<TokenPair> refresh({required String refreshToken}) {
    refreshCallCount++;
    return refreshCompleter.future;
  }

  @override
  Future<TokenPair> register({required String username, required String password, String? email}) =>
      throw UnimplementedError();
  @override
  Future<TokenPair> login({required String username, required String password}) => throw UnimplementedError();
  @override
  Future<void> logout({required String refreshToken}) => throw UnimplementedError();
  @override
  Future<String> requestPasswordReset({required String username}) => throw UnimplementedError();
  @override
  Future<void> confirmPasswordReset({required String token, required String newPassword}) =>
      throw UnimplementedError();
}

Future<void> pumpMicrotasks([int times = 10]) async {
  for (var i = 0; i < times; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('attaches the current access token as a Bearer header', () async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'good-token', refreshToken: 'r');
    final authApi = FakeAuthApi();
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1'));
    dio.interceptors.add(AuthInterceptor(
      dio: dio,
      tokenStorage: tokenStorage,
      authApi: authApi,
      onUnrecoverableRefreshFailure: () async {},
    ));
    dio.interceptors.add(acceptOnlyToken(() => 'good-token'));

    final response = await dio.get('/ping');

    expect(response.statusCode, 200);
  });

  test('a 401 triggers a refresh and retries the original request once', () async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'stale-token', refreshToken: 'old-refresh');
    final authApi = FakeAuthApi()
      ..nextTokenPair = const TokenPair(accessToken: 'fresh-token', refreshToken: 'fresh-refresh');
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1'));
    dio.interceptors.add(AuthInterceptor(
      dio: dio,
      tokenStorage: tokenStorage,
      authApi: authApi,
      onUnrecoverableRefreshFailure: () async {},
    ));
    dio.interceptors.add(acceptOnlyToken(() => 'fresh-token'));

    final response = await dio.get('/ping');

    expect(response.statusCode, 200);
    expect(authApi.calls.where((c) => c == 'refresh').length, 1);
    expect(await tokenStorage.readAccessToken(), 'fresh-token');
    expect(await tokenStorage.readRefreshToken(), 'fresh-refresh');
  });

  test('a repeated 401 after the retry does not loop - the error propagates', () async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'stale-token', refreshToken: 'old-refresh');
    final authApi = FakeAuthApi()
      ..nextTokenPair = const TokenPair(accessToken: 'still-not-good-enough', refreshToken: 'r2');
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1'));
    dio.interceptors.add(AuthInterceptor(
      dio: dio,
      tokenStorage: tokenStorage,
      authApi: authApi,
      onUnrecoverableRefreshFailure: () async {},
    ));
    // nothing this fake ever accepts - both the original and the retry get 401
    dio.interceptors.add(acceptOnlyToken(() => 'nothing-accepted'));

    await expectLater(() => dio.get('/ping'), throwsA(isA<DioException>()));
    expect(authApi.calls.where((c) => c == 'refresh').length, 1);
  });

  test('concurrent 401s share a single in-flight refresh (single-flight)', () async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'stale-token', refreshToken: 'old-refresh');
    final authApi = SlowRefreshAuthApi();
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1'));
    dio.interceptors.add(AuthInterceptor(
      dio: dio,
      tokenStorage: tokenStorage,
      authApi: authApi,
      onUnrecoverableRefreshFailure: () async {},
    ));
    dio.interceptors.add(acceptOnlyToken(() => 'fresh-token'));

    final future1 = dio.get('/a');
    final future2 = dio.get('/b');
    final future3 = dio.get('/c');

    // Let all three requests reach the "awaiting the refresh" point before
    // the refresh ever resolves - this is what makes the assertion below
    // proof of single-flight rather than a timing-dependent guess.
    await pumpMicrotasks();
    expect(authApi.refreshCallCount, 1);

    authApi.refreshCompleter.complete(const TokenPair(accessToken: 'fresh-token', refreshToken: 'fresh-refresh'));
    final responses = await Future.wait([future1, future2, future3]);

    expect(responses.every((r) => r.statusCode == 200), isTrue);
    expect(authApi.refreshCallCount, 1);
  });

  test('an unrecoverable refresh failure clears storage, invokes the callback, propagates the original error', () async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'stale-token', refreshToken: 'dead-refresh');
    final authApi = FakeAuthApi()..nextError = const ApiException('invalid or expired refresh token', statusCode: 401);
    var callbackInvoked = false;
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1'));
    dio.interceptors.add(AuthInterceptor(
      dio: dio,
      tokenStorage: tokenStorage,
      authApi: authApi,
      onUnrecoverableRefreshFailure: () async {
        callbackInvoked = true;
      },
    ));
    dio.interceptors.add(acceptOnlyToken(() => 'never-valid'));

    await expectLater(() => dio.get('/ping'), throwsA(isA<DioException>()));

    expect(callbackInvoked, isTrue);
    expect(await tokenStorage.readAccessToken(), isNull);
    expect(await tokenStorage.readRefreshToken(), isNull);
  });

  test('a non-401 error is passed through without attempting a refresh', () async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'any-token', refreshToken: 'r');
    final authApi = FakeAuthApi();
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1'));
    dio.interceptors.add(AuthInterceptor(
      dio: dio,
      tokenStorage: tokenStorage,
      authApi: authApi,
      onUnrecoverableRefreshFailure: () async {},
    ));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // `true` so this reaches AuthInterceptor.onError for real, proving
          // its passthrough branch (non-401 -> handler.next) rather than
          // passing "by accident" because the error-interceptor chain was
          // skipped entirely - see the comment in acceptOnlyToken above.
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: 500, data: {'error': 'server error'}),
              type: DioExceptionType.badResponse,
            ),
            true,
          );
        },
      ),
    );

    await expectLater(() => dio.get('/ping'), throwsA(isA<DioException>()));
    expect(authApi.calls, isEmpty);
  });
}
