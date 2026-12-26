import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_models.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// Every `/api/v1/admin/*` call this console makes.
///
/// An interface with one Dio implementation, so tests can hand screens a
/// fake without a live backend - the same shape the user-facing app uses
/// for its own API classes.
abstract class AdminApi {
  Future<List<AdminUser>> listUsers();
  Future<void> setUserDisabled({required int userId, required bool disabled});
  Future<DeletedAccount> deleteUser(int userId);
  Future<void> resetPassword({required int userId, required String newPassword});
  Future<int> revokeSessions(int userId);
  Future<List<Lockout>> listLockouts();
  Future<void> clearLockout(String username);
  Future<SystemSnapshot> system();
  Future<StorageInventory> storage();
  Future<String> backupDatabase({required int userId, required String name});
  Future<int> deleteOrphan(int userId);
}

class DioAdminApi implements AdminApi {
  const DioAdminApi(this._dio);

  final Dio _dio;

  /// Turns dio's exception into this app's, keeping the backend's own
  /// `{"error": "..."}` wording. That wording is worth preserving
  /// verbatim: the admin API's refusals explain themselves ("That user
  /// still exists - delete the account first"), and paraphrasing them
  /// here would mean maintaining the same explanation twice.
  Never _rethrow(DioException e) {
    final data = e.response?.data;
    final message = (data is Map && data['error'] is String)
        ? data['error'] as String
        : (e.message ?? 'Could not reach the server.');
    throw ApiException(message, statusCode: e.response?.statusCode);
  }

  Future<T> _call<T>(Future<Response<dynamic>> Function() request, T Function(dynamic) parse) async {
    try {
      return parse((await request()).data);
    } on DioException catch (e) {
      _rethrow(e);
    }
  }

  List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) fromJson) {
    if (data is! List) return const [];
    return data.whereType<Map<String, dynamic>>().map(fromJson).toList();
  }

  Map<String, dynamic> _map(dynamic data) {
    return data is Map<String, dynamic> ? data : const {};
  }

  @override
  Future<List<AdminUser>> listUsers() {
    return _call(() => _dio.get('/admin/users'), (d) => _list(d, AdminUser.fromJson));
  }

  @override
  Future<void> setUserDisabled({required int userId, required bool disabled}) {
    final action = disabled ? 'disable' : 'enable';
    return _call(() => _dio.post('/admin/users/$userId/$action'), (_) {});
  }

  @override
  Future<DeletedAccount> deleteUser(int userId) {
    return _call(() => _dio.delete('/admin/users/$userId'), (d) => DeletedAccount.fromJson(_map(d)));
  }

  @override
  Future<void> resetPassword({required int userId, required String newPassword}) {
    return _call(
      () => _dio.post('/admin/users/$userId/password', data: {'new_password': newPassword}),
      (_) {},
    );
  }

  @override
  Future<int> revokeSessions(int userId) {
    return _call(
      () => _dio.delete('/admin/users/$userId/sessions'),
      (d) => _map(d)['sessions_revoked'] is int ? _map(d)['sessions_revoked'] as int : 0,
    );
  }

  @override
  Future<List<Lockout>> listLockouts() {
    return _call(() => _dio.get('/admin/lockouts'), (d) => _list(d, Lockout.fromJson));
  }

  @override
  Future<void> clearLockout(String username) {
    return _call(() => _dio.delete('/admin/lockouts/${Uri.encodeComponent(username)}'), (_) {});
  }

  @override
  Future<SystemSnapshot> system() {
    return _call(() => _dio.get('/admin/system'), (d) => SystemSnapshot.fromJson(_map(d)));
  }

  @override
  Future<StorageInventory> storage() {
    return _call(() => _dio.get('/admin/storage'), (d) => StorageInventory.fromJson(_map(d)));
  }

  @override
  Future<String> backupDatabase({required int userId, required String name}) {
    return _call(
      () => _dio.post('/admin/storage/$userId/$name/backup'),
      (d) => _map(d)['file'] is String ? _map(d)['file'] as String : '',
    );
  }

  @override
  Future<int> deleteOrphan(int userId) {
    return _call(
      () => _dio.delete('/admin/storage/orphans/$userId'),
      (d) => _map(d)['freed_bytes'] is int ? _map(d)['freed_bytes'] as int : 0,
    );
  }
}

final adminApiProvider = Provider<AdminApi>((ref) => DioAdminApi(ref.watch(apiClientProvider)));
