import 'package:dio/dio.dart';

import 'api_exception.dart';

class ItemVersionConflictException implements Exception {
  const ItemVersionConflictException(this.currentItem);
  final Map<String, dynamic> currentItem;
}

class MissingFieldsException implements Exception {
  const MissingFieldsException(this.missingFields);
  final List<Map<String, dynamic>> missingFields;
}

abstract class ItemsApi {
  Future<List<Map<String, dynamic>>> list();
  Future<Map<String, dynamic>> get(int id);
  Future<Map<String, dynamic>> create(Map<String, dynamic> fields);
  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> fields, {required int version});
  Future<void> delete(int id);
  Future<Map<String, dynamic>> advance(int id, {Map<String, dynamic> fields});
  Future<int> batchUpdate(List<int> ids, Map<String, dynamic> updates);
  Future<Map<String, dynamic>> setPaidDate(int id, String paidDate);
  Future<List<Map<String, dynamic>>> getLog(int id);
  Future<void> postLog(int id, String note);
  Future<List<Map<String, dynamic>>> getPrices(int id);
  Future<List<Map<String, dynamic>>> getSales(int id);
  Future<Map<String, dynamic>> updateSaleReturnShippingCost(int itemId, int saleId, double returnShippingCost);
  Future<Map<String, dynamic>> relistPlatforms(int id);
  Future<Map<String, dynamic>> resetRelistedCount(int id);
  Future<Map<String, dynamic>> importCsv(String content);
}

class DioItemsApi implements ItemsApi {
  const DioItemsApi(this._dio);

  final Dio _dio;

  Never _throwMappedException(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['error'] == 'version_conflict' && data['current'] is Map) {
      throw ItemVersionConflictException((data['current'] as Map).cast<String, dynamic>());
    }
    if (data is Map && data['error'] == 'missing_fields' && data['missing_fields'] is List) {
      throw MissingFieldsException(
        (data['missing_fields'] as List).map((e) => (e as Map).cast<String, dynamic>()).toList(),
      );
    }
    final message = (data is Map && data['error'] is String)
        ? data['error'] as String
        : (e.message ?? 'Network error - check your connection and try again.');
    throw ApiException(message, statusCode: e.response?.statusCode);
  }

  @override
  Future<List<Map<String, dynamic>>> list() async {
    try {
      final response = await _dio.get('/items');
      return (response.data as List).map((e) => (e as Map).cast<String, dynamic>()).toList();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> get(int id) async {
    try {
      final response = await _dio.get('/items/$id');
      return (response.data as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> fields) async {
    try {
      final response = await _dio.post('/items', data: fields);
      return ((response.data as Map)['item'] as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> fields, {required int version}) async {
    try {
      final response = await _dio.put('/items/$id', data: {...fields, 'version': version});
      return ((response.data as Map)['item'] as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await _dio.delete('/items/$id');
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> advance(int id, {Map<String, dynamic> fields = const {}}) async {
    try {
      final response = await _dio.post('/items/$id/advance', data: fields);
      return ((response.data as Map)['item'] as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<int> batchUpdate(List<int> ids, Map<String, dynamic> updates) async {
    try {
      final response = await _dio.post('/items/batch', data: {'ids': ids, 'updates': updates});
      return (response.data as Map)['count'] as int;
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> setPaidDate(int id, String paidDate) async {
    try {
      final response = await _dio.post('/items/$id/paid-date', data: {'paid_date': paidDate});
      return ((response.data as Map)['item'] as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getLog(int id) async {
    try {
      final response = await _dio.get('/items/$id/log');
      return (response.data as List).map((e) => (e as Map).cast<String, dynamic>()).toList();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<void> postLog(int id, String note) async {
    try {
      await _dio.post('/items/$id/log', data: {'note': note});
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getPrices(int id) async {
    try {
      final response = await _dio.get('/items/$id/prices');
      return (response.data as List).map((e) => (e as Map).cast<String, dynamic>()).toList();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getSales(int id) async {
    try {
      final response = await _dio.get('/items/$id/sales');
      return (response.data as List).map((e) => (e as Map).cast<String, dynamic>()).toList();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> updateSaleReturnShippingCost(int itemId, int saleId, double returnShippingCost) async {
    try {
      final response = await _dio.put('/items/$itemId/sales/$saleId', data: {'return_shipping_cost': returnShippingCost});
      return ((response.data as Map)['sale'] as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> relistPlatforms(int id) async {
    try {
      final response = await _dio.post('/items/$id/relist-platforms');
      return ((response.data as Map)['item'] as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> resetRelistedCount(int id) async {
    try {
      final response = await _dio.post('/items/$id/reset-relisted');
      return ((response.data as Map)['item'] as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> importCsv(String content) async {
    try {
      final response = await _dio.post('/items/import', data: {'content': content});
      return (response.data as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }
}
