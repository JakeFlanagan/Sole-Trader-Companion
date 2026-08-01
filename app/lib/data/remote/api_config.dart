import 'package:flutter_riverpod/legacy.dart';

const String defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:5000/api/v1',
);

/// The base URL every Dio client in the app should use. Seeded from
/// [defaultApiBaseUrl] but overridden at startup (see main.dart) with
/// whatever's in [ServerConfigStorage], and mutated at runtime by
/// [showConnectionDialog] - every provider that watches this instead of
/// reading [defaultApiBaseUrl] directly rebuilds automatically when the
/// user changes server.
final baseUrlProvider = StateProvider<String>((ref) => defaultApiBaseUrl);
