import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/items_api.dart';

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
    test('GET /items returns the raw item list', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 200,
        data: [
          {'id': 1, 'name': 'Widget'},
          {'id': 2, 'name': 'Gadget'},
        ],
        onCapture: (o) => captured = o,
      );
      final api = DioItemsApi(dio);

      final items = await api.list();

      expect(items.length, 2);
      expect(items[0]['name'], 'Widget');
      expect(captured!.path, '/items');
      expect(captured!.method, 'GET');
    });
  });

  group('get', () {
    test('GET /items/<id> returns the item', () async {
      RequestOptions? captured;
      final dio = scriptedDio(statusCode: 200, data: {'id': 5, 'name': 'One'}, onCapture: (o) => captured = o);
      final api = DioItemsApi(dio);

      final item = await api.get(5);

      expect(item['name'], 'One');
      expect(captured!.path, '/items/5');
    });

    test('404 throws ApiException', () async {
      final dio = scriptedDio(statusCode: 404, data: {'error': 'Not found'});
      final api = DioItemsApi(dio);

      await expectLater(() => api.get(999), throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)));
    });
  });

  group('create', () {
    test('POST /items sends fields, returns the created item', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 201,
        data: {
          'item': {'id': 10, 'name': 'New Item', 'version': 1},
          'warning': null,
        },
        onCapture: (o) => captured = o,
      );
      final api = DioItemsApi(dio);

      final item = await api.create({'name': 'New Item'});

      expect(item['id'], 10);
      expect(item['version'], 1);
      expect(captured!.path, '/items');
      expect(captured!.data, {'name': 'New Item'});
    });
  });

  group('update', () {
    test('PUT /items/<id> sends fields + version, returns the updated item', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 200,
        data: {
          'item': {'id': 5, 'name': 'Renamed', 'version': 2},
        },
        onCapture: (o) => captured = o,
      );
      final api = DioItemsApi(dio);

      final item = await api.update(5, {'name': 'Renamed'}, version: 1);

      expect(item['version'], 2);
      expect(captured!.path, '/items/5');
      expect(captured!.data, {'name': 'Renamed', 'version': 1});
    });

    test('409 version_conflict throws ItemVersionConflictException with the current item', () async {
      final dio = scriptedDio(
        statusCode: 409,
        data: {
          'error': 'version_conflict',
          'current': {'id': 5, 'name': 'Someone else edited this', 'version': 3},
        },
      );
      final api = DioItemsApi(dio);

      await expectLater(
        () => api.update(5, {'name': 'Mine'}, version: 1),
        throwsA(isA<ItemVersionConflictException>().having((e) => e.currentItem['version'], 'currentItem.version', 3)),
      );
    });

    test('400 missing_fields throws MissingFieldsException', () async {
      final dio = scriptedDio(
        statusCode: 400,
        data: {
          'error': 'missing_fields',
          'missing_fields': [
            {'field': 'tracking_ref', 'type': 'text', 'label': 'Tracking reference'},
          ],
        },
      );
      final api = DioItemsApi(dio);

      await expectLater(
        () => api.update(5, {'sub_status': 'Shipped'}, version: 1),
        throwsA(isA<MissingFieldsException>().having((e) => e.missingFields.single['field'], 'field', 'tracking_ref')),
      );
    });

    test('a plain 400 (not missing_fields) throws ApiException', () async {
      final dio = scriptedDio(statusCode: 400, data: {'error': 'cost_price must be a number'});
      final api = DioItemsApi(dio);

      await expectLater(
        () => api.update(5, {'cost_price': 'abc'}, version: 1),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', 'cost_price must be a number')),
      );
    });
  });

  group('delete', () {
    test('DELETE /items/<id>', () async {
      RequestOptions? captured;
      final dio = scriptedDio(statusCode: 200, data: {'ok': true}, onCapture: (o) => captured = o);
      final api = DioItemsApi(dio);

      await api.delete(7);

      expect(captured!.path, '/items/7');
      expect(captured!.method, 'DELETE');
    });
  });

  group('advance', () {
    test('POST /items/<id>/advance with no body, returns the advanced item', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 200,
        data: {
          'item': {'id': 5, 'sub_status': 'Shipped'},
        },
        onCapture: (o) => captured = o,
      );
      final api = DioItemsApi(dio);

      final item = await api.advance(5);

      expect(item['sub_status'], 'Shipped');
      expect(captured!.path, '/items/5/advance');
      expect(captured!.data, {});
    });

    test('advance with supplied fields sends them in the body', () async {
      RequestOptions? captured;
      final dio = scriptedDio(
        statusCode: 200,
        data: {
          'item': {'id': 5, 'sub_status': 'Shipped'},
        },
        onCapture: (o) => captured = o,
      );
      final api = DioItemsApi(dio);

      await api.advance(5, fields: {'tracking_ref': 'TRACK123'});

      expect(captured!.data, {'tracking_ref': 'TRACK123'});
    });

    test('409 missing_fields throws MissingFieldsException', () async {
      final dio = scriptedDio(
        statusCode: 409,
        data: {
          'error': 'missing_fields',
          'missing_fields': [
            {'field': 'status_date', 'type': 'date', 'label': 'Payment due date'},
          ],
        },
      );
      final api = DioItemsApi(dio);

      await expectLater(
        () => api.advance(5),
        throwsA(isA<MissingFieldsException>().having((e) => e.missingFields.single['label'], 'label', 'Payment due date')),
      );
    });
  });

  group('batchUpdate', () {
    test('POST /items/batch sends ids + updates, returns the count', () async {
      RequestOptions? captured;
      final dio = scriptedDio(statusCode: 200, data: {'ok': true, 'count': 3}, onCapture: (o) => captured = o);
      final api = DioItemsApi(dio);

      final count = await api.batchUpdate([1, 2, 3], {'packed': true});

      expect(count, 3);
      expect(captured!.path, '/items/batch');
      expect(captured!.data, {'ids': [1, 2, 3], 'updates': {'packed': true}});
    });
  });
}
