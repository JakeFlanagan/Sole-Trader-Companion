import 'dart:convert';

/// Best-effort decode of a JWT's payload claims, without verifying its
/// signature.
///
/// Read the warning before using any of this for a decision: a token is
/// three base64 segments the holder can rewrite at will, and nothing here
/// checks the signature. Every claim this file returns is therefore a
/// *hint about what the server will probably say*, never an answer in its
/// own right. What actually gates this console is `_require_admin` in the
/// backend's `blueprints/admin.py`, which reads the same claim out of a
/// signature-verified token and returns 403 when it is not `admin`.
///
/// So [roleFromAccessToken] decides what to *show*, and the API decides
/// what to *allow*. Editing your own stored token to say `"role":"admin"`
/// gets you a console full of buttons that all return 403.
///
/// Returns null for anything that is not a well-formed base64url/JSON JWT
/// payload - callers fall back to a safe default rather than propagating
/// the failure.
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

/// The JWT's `role` claim (see the backend's
/// `auth_middleware.generate_access_token`). Returns null when the token
/// is malformed or carries no role at all - which the caller must treat as
/// "not an admin", the same way the backend's own `g.role` defaults to
/// `"user"` for a token minted before roles existed.
String? roleFromAccessToken(String? token) {
  if (token == null) return null;
  final role = decodeJwtPayload(token)?['role'];
  return role is String ? role : null;
}

/// The JWT's `username` claim - shown in the app bar, and used to stop an
/// admin acting on their own account by mistake.
String? usernameFromAccessToken(String? token) {
  if (token == null) return null;
  final username = decodeJwtPayload(token)?['username'];
  return username is String ? username : null;
}

/// The JWT's `user_id` claim. The console compares it against each row's
/// id so it can grey out the actions the backend would refuse anyway (you
/// cannot disable, delete or admin-reset your own account) rather than
/// offering a button that only ever returns 400.
int? userIdFromAccessToken(String? token) {
  if (token == null) return null;
  final userId = decodeJwtPayload(token)?['user_id'];
  if (userId is int) return userId;
  if (userId is String) return int.tryParse(userId);
  return null;
}
