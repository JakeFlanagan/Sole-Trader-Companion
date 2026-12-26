import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/jwt.dart';

/// Builds a JWT with the given payload claims, base64url-encoded the same
/// way a real one is (unpadded, per RFC 7519) - header and signature
/// segments are dummy text, since decodeJwtPayload never verifies them.
String _fakeJwt(Map<String, dynamic> payload) {
  String segment(Object data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
  return '${segment({
        'alg': 'HS256',
      })}.${segment(payload)}.signature';
}

void main() {
  group('decodeJwtPayload', () {
    test('decodes a well-formed token\'s payload claims', () {
      final token = _fakeJwt({'user_id': 42, 'username': 'alice'});
      expect(decodeJwtPayload(token), {'user_id': 42, 'username': 'alice'});
    });

    test('returns null for a token with the wrong number of segments', () {
      expect(decodeJwtPayload('not-a-jwt'), isNull);
      expect(decodeJwtPayload('a.b'), isNull);
      expect(decodeJwtPayload('a.b.c.d'), isNull);
    });

    test('returns null for a payload segment that is not valid base64/JSON', () {
      expect(decodeJwtPayload('a.not-valid-base64-json!!!.c'), isNull);
    });
  });

  group('accountKeyFromAccessToken', () {
    test('returns the stringified user_id claim', () {
      final token = _fakeJwt({'user_id': 7, 'username': 'jake'});
      expect(accountKeyFromAccessToken(token), '7');
    });

    test('returns empty string for a null token', () {
      expect(accountKeyFromAccessToken(null), '');
    });

    test('returns empty string for a malformed token', () {
      expect(accountKeyFromAccessToken('garbage'), '');
    });

    test('returns empty string when user_id is missing', () {
      final token = _fakeJwt({'username': 'jake'});
      expect(accountKeyFromAccessToken(token), '');
    });

    // Regression guard for the path-traversal concern documented in
    // jwt.dart: since the signature is never verified, a user could hand-
    // craft their own locally-stored token - this must never flow a
    // non-digit claim through into what becomes a local sqlite filename.
    test('rejects a non-numeric user_id claim (e.g. a path-traversal attempt)', () {
      final token = _fakeJwt({'user_id': '../../etc/passwd'});
      expect(accountKeyFromAccessToken(token), '');
    });

    test('rejects a negative user_id claim', () {
      final token = _fakeJwt({'user_id': -1});
      expect(accountKeyFromAccessToken(token), '');
    });

    test('accepts a numeric-string user_id claim', () {
      final token = _fakeJwt({'user_id': '99'});
      expect(accountKeyFromAccessToken(token), '99');
    });
  });
}
