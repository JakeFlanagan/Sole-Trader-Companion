import 'package:dio/dio.dart';

import 'api_exception.dart';

abstract class StatsApi {
  Future<Map<String, dynamic>> getStats();
}

class DioStatsApi implements StatsApi {
  const DioStatsApi(this._dio);

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> getStats() async {
    try {
      final response = await _dio.get('/stats');
      return (response.data as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = (data is Map && data['error'] is String)
          ? data['error'] as String
          : (e.message ?? 'Network error - check your connection and try again.');
      throw ApiException(message, statusCode: e.response?.statusCode);
    }
  }
}
