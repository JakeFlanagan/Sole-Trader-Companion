import 'package:flutter_test/flutter_test.dart';
import 'package:stc_admin_flutter/data/local/jwt.dart';

import '../support/fakes.dart';

void main() {
  test('reads role, username and user id out of a token', () {
    final token = fakeJwt(role: 'admin', username: 'jake', userId: 42);
    expect(roleFromAccessToken(token), 'admin');
    expect(usernameFromAccessToken(token), 'jake');
    expect(userIdFromAccessToken(token), 42);
  });

  test('a plain user token reports its real role, not admin', () {
    expect(roleFromAccessToken(fakeJwt(role: 'user')), 'user');
  });

  test('malformed and absent tokens read as null rather than throwing', () {
    // Every one of these reaches this code as a stored value that survived
    // a browser, a logout half-done, or a hand edit. None of them may take
    // the app down on startup.
    for (final token in [null, '', 'not-a-jwt', 'a.b', 'a.b.c', 'a.!!!.c']) {
      expect(roleFromAccessToken(token), isNull, reason: 'role from ${token ?? 'null'}');
      expect(usernameFromAccessToken(token), isNull, reason: 'username from ${token ?? 'null'}');
      expect(userIdFromAccessToken(token), isNull, reason: 'user id from ${token ?? 'null'}');
    }
  });
}
