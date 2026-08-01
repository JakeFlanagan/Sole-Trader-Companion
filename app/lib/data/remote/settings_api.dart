import 'package:dio/dio.dart';

import 'api_exception.dart';

abstract class SettingsApi {
  Future<Map<String, dynamic>> get();
  Future<Map<String, dynamic>> update(Map<String, dynamic> fields, {required int version});
}

class DioSettingsApi implements SettingsApi {
  const DioSettingsApi(this._dio);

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
  Future<Map<String, dynamic>> get() async {
    try {
      final response = await _dio.get('/settings');
      return (response.data as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }

  /// `PUT /settings` only overwrites the keys present in [fields] - callers
  /// send just what changed, not the whole blob (see API.md's Settings
  /// section).
  @override
  Future<Map<String, dynamic>> update(Map<String, dynamic> fields, {required int version}) async {
    try {
      final response = await _dio.put('/settings', data: {...fields, 'version': version});
      // PUT /settings only returns {ok, version} - the caller (SettingsSyncHandler)
      // merges that new version back onto its own already-known full blob.
      return (response.data as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      _throwMappedException(e);
    }
  }
}
