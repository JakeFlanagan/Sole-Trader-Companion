import 'package:dio/dio.dart';

import 'api_exception.dart';

abstract class PlatformsApi {
  Future<List<Map<String, dynamic>>> list();
}

class DioPlatformsApi implements PlatformsApi {
  const DioPlatformsApi(this._dio);

  final Dio _dio;

  @override
  Future<List<Map<String, dynamic>>> list() async {
    try {
      final response = await _dio.get('/platforms');
      return (response.data as List).map((e) => (e as Map).cast<String, dynamic>()).toList();
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = (data is Map && data['error'] is String)
          ? data['error'] as String
          : (e.message ?? 'Network error - check your connection and try again.');
      throw ApiException(message, statusCode: e.response?.statusCode);
    }
  }
}
