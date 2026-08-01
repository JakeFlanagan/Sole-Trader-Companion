class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// A `409 version_conflict` response shared by every `version`-gated
/// resource (Expenses, Templates, Settings - see API.md). Items has its own
/// [ApiException] subclass with the same shape (`ItemVersionConflictException`
/// in `items_api.dart`), predating this one; not worth an invasive rename
/// just to unify them.
class VersionConflictException implements Exception {
  const VersionConflictException(this.current);
  final Map<String, dynamic> current;
}
