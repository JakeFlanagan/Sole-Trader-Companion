import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';

Dio scriptedDio({required int statusCode, required dynamic data, void Function(RequestOptions options)? onCapture}) {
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
  group('list', () {
    test('parses databases and active from GET /databases', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 200,
        data: {
          'databases': ['clearout', 'sole_trader'],
          'active': 'clearout',
        },
        onCapture: (o) => captured = o,
      );
      final api = DioDatabasesApi(dio);

      final result = await api.list();

      expect(result.databases, ['clearout', 'sole_trader']);
      expect(result.active, 'clearout');
      expect(captured!.path, '/databases');
      expect(captured!.method, 'GET');
    });

    test('active is null for a brand-new user with no databases', () async {
      final dio = scriptedDio(statusCode: 200, data: {'databases': [], 'active': null});
      final api = DioDatabasesApi(dio);

      final result = await api.list();

      expect(result.databases, isEmpty);
      expect(result.active, isNull);
    });
  });

  group('create', () {
    test('sends the name, returns the (possibly-normalized) created name', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 200,
        data: {'ok': true, 'name': 'sole_trader'},
        onCapture: (o) => captured = o,
      );
      final api = DioDatabasesApi(dio);

      final name = await api.create(name: 'Sole Trader');

      expect(name, 'sole_trader');
      expect(captured!.path, '/databases');
      expect(captured!.method, 'POST');
      expect(captured!.data, {'name': 'Sole Trader'});
    });

    test('409 (already exists) throws ApiException', () async {
      final dio = scriptedDio(statusCode: 409, data: {'error': 'Already exists'});
      final api = DioDatabasesApi(dio);

      await expectLater(
        () => api.create(name: 'clearout'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 409)),
      );
    });

    test('400 (invalid name) throws ApiException', () async {
      final dio = scriptedDio(statusCode: 400, data: {'error': 'Invalid name'});
      final api = DioDatabasesApi(dio);

      await expectLater(
        () => api.create(name: '!!!'),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Invalid name')),
      );
    });
  });

  group('switchTo', () {
    test('sends the name, returns the new active name', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 200,
        data: {'ok': true, 'active': 'sole_trader'},
        onCapture: (o) => captured = o,
      );
      final api = DioDatabasesApi(dio);

      final active = await api.switchTo(name: 'sole_trader');

      expect(active, 'sole_trader');
      expect(captured!.path, '/databases/switch');
      expect(captured!.data, {'name': 'sole_trader'});
    });

    test('404 (not found) throws ApiException', () async {
      final dio = scriptedDio(statusCode: 404, data: {'error': 'Not found'});
      final api = DioDatabasesApi(dio);

      await expectLater(
        () => api.switchTo(name: 'nonexistent'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)),
      );
    });
  });

  group('delete', () {
    test('sends DELETE to /databases/<name>', () async {
      RequestOptions? captured;
      final dio = scriptedDio(statusCode: 200, data: {'ok': true}, onCapture: (o) => captured = o);
      final api = DioDatabasesApi(dio);

      await api.delete(name: 'old_db');

      expect(captured!.path, '/databases/old_db');
      expect(captured!.method, 'DELETE');
    });

    test('400 (deleting the active database) throws ApiException', () async {
      final dio = scriptedDio(statusCode: 400, data: {'error': 'Cannot delete active database'});
      final api = DioDatabasesApi(dio);

      await expectLater(
        () => api.delete(name: 'clearout'),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Cannot delete active database')),
      );
    });
  });
}
