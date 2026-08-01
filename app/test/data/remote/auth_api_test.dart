import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/auth_api.dart';

/// Builds a Dio instance whose every request is intercepted and resolved/
/// rejected from a script, without touching the network - dio's own
/// documented InterceptorsWrapper.onRequest pattern (see dio's README),
/// not a mocking framework. `onRequest` receives the captured RequestOptions
/// so tests can assert on the path/method/body DioAuthApi actually sent.
Dio scriptedDio({
  required int statusCode,
  required dynamic data,
  void Function(RequestOptions options)? onCapture,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        onCapture?.call(options);
        if (statusCode >= 200 && statusCode < 300) {
          handler.resolve(Response(requestOptions: options, statusCode: statusCode, data: data));
        } else {
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: statusCode, data: data),
              type: DioExceptionType.badResponse,
            ),
          );
        }
      },
    ),
  );
  return dio;
}

void main() {
  group('register', () {
    test('sends username/password/email and parses the token pair', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 201,
        data: {'access_token': 'a1', 'refresh_token': 'r1'},
        onCapture: (o) => captured = o,
      );
      final api = DioAuthApi(dio);

      final tokens = await api.register(username: 'alice', password: 'password123', email: 'a@example.com');

      expect(tokens.accessToken, 'a1');
      expect(tokens.refreshToken, 'r1');
      expect(captured!.path, '/auth/register');
      expect(captured!.method, 'POST');
      expect(captured!.data, {'username': 'alice', 'password': 'password123', 'email': 'a@example.com'});
    });

    test('omits email from the body when not provided', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 201,
        data: {'access_token': 'a1', 'refresh_token': 'r1'},
        onCapture: (o) => captured = o,
      );
      final api = DioAuthApi(dio);

      await api.register(username: 'alice', password: 'password123');

      expect(captured!.data, {'username': 'alice', 'password': 'password123'});
    });

    test('409 (username taken) throws ApiException with the backend message', () async {
      final dio = scriptedDio(statusCode: 409, data: {'error': 'username already taken'});
      final api = DioAuthApi(dio);

      await expectLater(
        () => api.register(username: 'alice', password: 'password123'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', 'username already taken')
              .having((e) => e.statusCode, 'statusCode', 409),
        ),
      );
    });
  });

  group('login', () {
    test('sends username/password, parses token pair', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 200,
        data: {'access_token': 'a2', 'refresh_token': 'r2'},
        onCapture: (o) => captured = o,
      );
      final api = DioAuthApi(dio);

      final tokens = await api.login(username: 'bob', password: 'hunter22');

      expect(tokens.accessToken, 'a2');
      expect(captured!.path, '/auth/login');
      expect(captured!.data, {'username': 'bob', 'password': 'hunter22'});
    });

    test('401 (invalid credentials) throws ApiException', () async {
      final dio = scriptedDio(statusCode: 401, data: {'error': 'invalid username or password'});
      final api = DioAuthApi(dio);

      await expectLater(
        () => api.login(username: 'bob', password: 'wrong'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
      );
    });

    test('429 (locked out) throws ApiException', () async {
      final dio = scriptedDio(statusCode: 429, data: {'error': 'too many failed attempts, try again later'});
      final api = DioAuthApi(dio);

      await expectLater(
        () => api.login(username: 'bob', password: 'wrong'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 429)),
      );
    });
  });

  group('refresh', () {
    test('sends refresh_token, parses fresh token pair', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 200,
        data: {'access_token': 'a3', 'refresh_token': 'r3'},
        onCapture: (o) => captured = o,
      );
      final api = DioAuthApi(dio);

      final tokens = await api.refresh(refreshToken: 'old-r');

      expect(tokens.refreshToken, 'r3');
      expect(captured!.path, '/auth/refresh');
      expect(captured!.data, {'refresh_token': 'old-r'});
    });
  });

  group('logout', () {
    test('sends refresh_token, succeeds on 204 with no body', () async {
      RequestOptions? captured;
      final dio = scriptedDio(statusCode: 204, data: null, onCapture: (o) => captured = o);
      final api = DioAuthApi(dio);

      await api.logout(refreshToken: 'r-to-kill');

      expect(captured!.path, '/auth/logout');
      expect(captured!.data, {'refresh_token': 'r-to-kill'});
    });
  });

  group('requestPasswordReset', () {
    test('sends username, returns the backend message', () async {
      final dio = scriptedDio(statusCode: 200, data: {'message': 'if an account with that username has an email on file, a reset link has been sent'});
      final api = DioAuthApi(dio);

      final message = await api.requestPasswordReset(username: 'alice');

      expect(message, 'if an account with that username has an email on file, a reset link has been sent');
    });
  });

  group('confirmPasswordReset', () {
    test('sends token/new_password, succeeds on 200', () async {
      RequestOptions? captured;
      final dio = scriptedDio(statusCode: 200, data: {'ok': true}, onCapture: (o) => captured = o);
      final api = DioAuthApi(dio);

      await api.confirmPasswordReset(token: 'reset-tok', newPassword: 'newpassword123');

      expect(captured!.path, '/auth/password-reset/confirm');
      expect(captured!.data, {'token': 'reset-tok', 'new_password': 'newpassword123'});
    });

    test('401 (invalid/expired token) throws ApiException', () async {
      final dio = scriptedDio(statusCode: 401, data: {'error': 'invalid or expired reset token'});
      final api = DioAuthApi(dio);

      await expectLater(
        () => api.confirmPasswordReset(token: 'bad', newPassword: 'newpassword123'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
      );
    });
  });
}
