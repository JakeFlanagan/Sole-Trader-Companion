import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'api_exception.dart';

class DatabasesListResult {
  const DatabasesListResult({required this.databases, required this.active});

  final List<String> databases;
  final String? active;
}

class DatabaseBackup {
  const DatabaseBackup({
    required this.file,
    required this.size,
    required this.modified,
  });

  factory DatabaseBackup.fromJson(Map<String, dynamic> json) {
    return DatabaseBackup(
      file: json['file'] as String,
      size: json['size'] as int,
      modified: json['modified'] as String,
    );
  }

  final String file;
  final int size;
  final String modified;
}

abstract class DatabasesApi {
  Future<DatabasesListResult> list();
  Future<String> create({required String name});
  Future<String> switchTo({required String name});
  Future<void> delete({required String name});
  Future<String> backup();
  Future<List<DatabaseBackup>> listBackups();
  Future<void> restoreBackup({required String file});
  Future<void> deleteBackup({required String file});
  Future<List<int>> exportDatabase({required String password});
  Future<String> importDatabase({
    required List<int> bytes,
    required String filename,
    required String name,
    required String password,
  });
}

class DioDatabasesApi implements DatabasesApi {
  const DioDatabasesApi(this._dio);

  final Dio _dio;

  Never _throwApiException(DioException e) {
    var data = e.response?.data;
    // exportDatabase() requests raw bytes (ResponseType.bytes) so a
    // successful download isn't run through the JSON decoder - but that
    // means an error response (still JSON) arrives as bytes here too and
    // needs decoding by hand to recover its `error` message.
    if (data is Uint8List) {
      try {
        data = jsonDecode(utf8.decode(data));
      } catch (_) {
        // not JSON - fall through to the generic message below
      }
    }
    final message = (data is Map && data['error'] is String)
        ? data['error'] as String
        : (e.message ?? 'Network error - check your connection and try again.');
    throw ApiException(message, statusCode: e.response?.statusCode);
  }

  @override
  Future<DatabasesListResult> list() async {
    try {
      final response = await _dio.get('/databases');
      final data = response.data as Map<String, dynamic>;
      return DatabasesListResult(
        databases: (data['databases'] as List).cast<String>(),
        active: data['active'] as String?,
      );
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<String> create({required String name}) async {
    try {
      final response = await _dio.post('/databases', data: {'name': name});
      return (response.data as Map<String, dynamic>)['name'] as String;
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<String> switchTo({required String name}) async {
    try {
      final response = await _dio.post('/databases/switch', data: {'name': name});
      return (response.data as Map<String, dynamic>)['active'] as String;
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<void> delete({required String name}) async {
    try {
      await _dio.delete('/databases/$name');
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<String> backup() async {
    try {
      final response = await _dio.post('/databases/backup');
      return (response.data as Map<String, dynamic>)['file'] as String;
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<List<DatabaseBackup>> listBackups() async {
    try {
      final response = await _dio.get('/databases/backups');
      return (response.data as List)
          .map((e) => DatabaseBackup.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<void> restoreBackup({required String file}) async {
    try {
      await _dio.post('/databases/restore', data: {'file': file});
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<void> deleteBackup({required String file}) async {
    try {
      await _dio.delete('/databases/backups/${Uri.encodeComponent(file)}');
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<List<int>> exportDatabase({required String password}) async {
    try {
      final response = await _dio.post(
        '/databases/export',
        data: {'password': password},
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data as Uint8List;
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<String> importDatabase({
    required List<int> bytes,
    required String filename,
    required String name,
    required String password,
  }) async {
    try {
      final formData = FormData.fromMap({
        'name': name,
        'password': password,
        'file': MultipartFile.fromBytes(bytes, filename: filename),
      });
      final response = await _dio.post('/databases/import', data: formData);
      return (response.data as Map<String, dynamic>)['name'] as String;
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }
}
