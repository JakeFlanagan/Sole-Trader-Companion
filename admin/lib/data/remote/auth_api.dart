import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_config.dart';
import 'api_exception.dart';

class TokenPair {
  const TokenPair({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  factory TokenPair.fromJson(Map<String, dynamic> json) {
    return TokenPair(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
    );
  }
}

/// Login, refresh, logout. Deliberately no `register`: this console never
/// creates accounts. The backend has no route that grants the admin role
/// either (`/auth/register` always makes a `user`), so a second admin is
/// made the same way the first one was - `ADMIN_USERNAME` in settings.cfg,
/// or a deliberate edit to auth.db. Putting a "new admin" button here
/// would be inventing a privilege-escalation path the API does not have.
abstract class AuthApi {
  Future<TokenPair> login({required String username, required String password});
  Future<TokenPair> refresh({required String refreshToken});
  Future<void> logout({required String refreshToken});
}

class DioAuthApi implements AuthApi {
  const DioAuthApi(this._dio);

  final Dio _dio;

  Never _throwApiException(DioException e) {
    final data = e.response?.data;
    final message = (data is Map && data['error'] is String)
        ? data['error'] as String
        : (e.message ?? 'Network error - check the server address and try again.');
    throw ApiException(message, statusCode: e.response?.statusCode);
  }

  @override
  Future<TokenPair> login({required String username, required String password}) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'username': username,
        'password': password,
      });
      return TokenPair.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<TokenPair> refresh({required String refreshToken}) async {
    try {
      final response = await _dio.post('/auth/refresh', data: {'refresh_token': refreshToken});
      return TokenPair.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    try {
      await _dio.post('/auth/logout', data: {'refresh_token': refreshToken});
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }
}

final authApiProvider = Provider<AuthApi>((ref) {
  return DioAuthApi(Dio(BaseOptions(baseUrl: ref.watch(baseUrlProvider))));
});
