import 'package:flutter_riverpod/legacy.dart';

/// Baked in at compile time (`--dart-define=API_BASE_URL=...` in the
/// Dockerfile), because `String.fromEnvironment` is resolved by the
/// compiler, not at runtime. The connection dialog can still point a
/// running console at a different backend; this is only where it starts.
const String defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:5000/api/v1',
);

/// The base URL every Dio client here uses. Seeded from
/// [defaultApiBaseUrl], overridden at startup with whatever
/// `ServerConfigStorage` remembers, and mutated by the connection dialog -
/// so anything that watches it rebuilds when the server changes.
final baseUrlProvider = StateProvider<String>((ref) => defaultApiBaseUrl);
