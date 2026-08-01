import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef HealthCheckFn = Future<bool> Function(String baseUrl);

/// Pings `<baseUrl>/health` (see stc-backend-flask's app.py - a trivial,
/// unauthenticated liveness probe) with a short timeout. Deliberately
/// builds its own throwaway [Dio] rather than using [apiClientProvider]:
/// the whole point is to test a *candidate* URL the user hasn't saved yet,
/// before it becomes the app's real base URL.
Future<bool> defaultHealthCheck(String baseUrl) async {
  try {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ));
    final response = await dio.get<dynamic>('/health');
    return response.statusCode == 200;
  } catch (_) {
    return false;
  }
}

final healthCheckProvider = Provider<HealthCheckFn>((ref) => defaultHealthCheck);
