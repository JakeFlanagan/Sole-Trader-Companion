import 'package:dio/dio.dart';

import 'api_exception.dart';

abstract class ExpensesApi {
  Future<List<Map<String, dynamic>>> list();
  Future<Map<String, dynamic>> create(Map<String, dynamic> fields);
  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> fields, {required int version});
  Future<void> delete(int id);
}

class DioExpensesApi implements ExpensesApi {
  const DioExpensesApi(this._dio);

  final Dio _dio;

  Never _throwMappedException(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['error'] == 'version_conflict' && data['current'] is Map) {
      throw VersionConflictException((data['current'] as Map).cast<String, dynamic>());
    }
    final message = (data is Map && data['error'] is String)
        ? data['error'] as String
        : (e.message ?? 'Network error - check your connection and try again.');
    throw ApiException(message, statusCode: e.response?.statusCode);
  }

  @override
  Future<List<Map<String, dynamic>>> list() async {
    try {
      final response = await _dio.get('/expenses');
      return (response.data as List).map((e) => (e as Map).cast<String, dynamic>()).toList();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> fields) async {
    try {
      final response = await _dio.post('/expenses', data: fields);
      return ((response.data as Map)['expense'] as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> fields, {required int version}) async {
    try {
      final response = await _dio.put('/expenses/$id', data: {...fields, 'version': version});
      return ((response.data as Map)['expense'] as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await _dio.delete('/expenses/$id');
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }
}
