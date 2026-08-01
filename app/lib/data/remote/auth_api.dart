import 'package:dio/dio.dart';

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

abstract class AuthApi {
  Future<TokenPair> register({required String username, required String password, String? email});
  Future<TokenPair> login({required String username, required String password});
  Future<TokenPair> refresh({required String refreshToken});
  Future<void> logout({required String refreshToken});
  Future<String> requestPasswordReset({required String username});
  Future<void> confirmPasswordReset({required String token, required String newPassword});
}

class DioAuthApi implements AuthApi {
  const DioAuthApi(this._dio);

  final Dio _dio;

  Never _throwApiException(DioException e) {
    final data = e.response?.data;
    final message = (data is Map && data['error'] is String)
        ? data['error'] as String
        : (e.message ?? 'Network error - check your connection and try again.');
    throw ApiException(message, statusCode: e.response?.statusCode);
  }

  @override
  Future<TokenPair> register({required String username, required String password, String? email}) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'username': username,
        'password': password,
        'email': ?email,
      });
      return TokenPair.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      _throwApiException(e);
    }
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

  @override
  Future<String> requestPasswordReset({required String username}) async {
    try {
      final response = await _dio.post('/auth/password-reset/request', data: {'username': username});
      return (response.data as Map<String, dynamic>)['message'] as String;
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }

  @override
  Future<void> confirmPasswordReset({required String token, required String newPassword}) async {
    try {
      await _dio.post('/auth/password-reset/confirm', data: {
        'token': token,
        'new_password': newPassword,
      });
    } on DioException catch (e) {
      _throwApiException(e);
    }
  }
}
