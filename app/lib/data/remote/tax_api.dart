import 'package:dio/dio.dart';

import 'api_exception.dart';

abstract class TaxApi {
  Future<Map<String, dynamic>> getReport({String? from, String? to});
  Future<String> getCsv({String? from, String? to});
}

class DioTaxApi implements TaxApi {
  const DioTaxApi(this._dio);

  final Dio _dio;

  Never _throwApiException(DioException e) {
    final data = e.response?.data;
    final message = (data is Map && data['error'] is String)
        ? data['error'] as String
        : (e.message ?? 'Network error - check your connection and try again.');
    throw ApiException(message, statusCode: e.response?.statusCode);
  }

  Map<String, dynamic> _rangeParams(String? from, String? to) => {
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
      };

  @override
  Future<Map<String, dynamic>> getReport({String? from, String? to}) async {
    try {
      final response = await _dio.get('/tax', queryParameters: _rangeParams(from, to));
      return (response.data as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<String> getCsv({String? from, String? to}) async {
    try {
      final response = await _dio.get<String>(
        '/tax/csv',
        queryParameters: _rangeParams(from, to),
        options: Options(responseType: ResponseType.plain),
      );
      return response.data ?? '';
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }
}
