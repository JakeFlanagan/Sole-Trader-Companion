import 'dart:convert';

/// Best-effort decode of a JWT's payload claims, without verifying its
/// signature - safe here because the result is only ever used as a local
/// cache-partition key (see [accountKeyFromAccessToken] and
/// `AppDatabase.forAccount`), never for an access-control decision; the
/// token itself is still verified server-side on every request (see
/// `stc-backend-flask/auth_middleware.py`'s `check_auth`), which is what
/// actually gates access. Returns null for anything that isn't a
/// well-formed, base64url/JSON JWT payload - callers fall back to a safe
/// default rather than propagate the failure.
Map<String, dynamic>? decodeJwtPayload(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;
  try {
    final decoded = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  }
}

/// The JWT's `user_id` claim, stringified - the stable per-account key
/// that gives each backend account its own local sqlite file (see
/// `AppDatabase.forAccount`'s docstring for why: without this, two
/// accounts sharing a device could see each other's locally-cached data).
/// Only accepts a claim that's actually a non-negative integer (matching
/// `auth_middleware.py`'s own `user_id: int` in `generate_access_token`)
/// rather than trusting arbitrary claim content verbatim - since the
/// signature isn't verified here, a user could otherwise hand-craft their
/// own locally-stored token with a `user_id` value designed to manipulate
/// the local file path (e.g. path traversal); restricting it to digits
/// forecloses that whole class of injection. Returns '' (the shared file
/// every account used before this feature existed) for any token this
/// can't extract a trustworthy id from.
String accountKeyFromAccessToken(String? token) {
  if (token == null) return '';
  final userId = decodeJwtPayload(token)?['user_id'];
  if (userId is int && userId >= 0) return userId.toString();
  if (userId is String && RegExp(r'^\d+$').hasMatch(userId)) return userId;
  return '';
}

/// The JWT's `username` claim (see `auth_middleware.py`'s
/// `generate_access_token`) - unverified locally like [decodeJwtPayload],
/// but only ever used for a display greeting, never an access decision.
/// Returns null for anything that isn't a well-formed token with a string
/// `username` claim.
String? usernameFromAccessToken(String? token) {
  if (token == null) return null;
  final username = decodeJwtPayload(token)?['username'];
  return username is String ? username : null;
}
