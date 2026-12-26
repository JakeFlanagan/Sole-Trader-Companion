/// Every failure this console shows a human comes through here, carrying
/// the backend's own `{"error": "..."}` string where there was one. The
/// status code travels with it because the admin API says different things
/// with the same words: a 403 means "your account is not an admin", a 400
/// on the same route means "the backend refused this particular action",
/// and the screens word themselves differently for each.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
