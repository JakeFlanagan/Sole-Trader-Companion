import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/app/app.dart';

void main() {
  setUp(() {
    // This test exercises the real SecureTokenStorage/DioAuthApi providers
    // (unmocked), since it only checks the unauthenticated redirect. Without
    // this, the platform channel behind FlutterSecureStorage is unavailable
    // in a plain `flutter test` run and readRefreshToken() throws instead of
    // returning null - matching Task 2's token_storage_test.dart precedent.
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('an app with no stored session lands on the login screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StcApp()));
    await tester.pumpAndSettle();

    // LoginScreen renders "Log in" both as its AppBar title and its submit
    // button label, so find.text('Log in') is ambiguous (finds 2 widgets).
    // The username field key is unique to LoginScreen and unambiguously
    // proves we landed there.
    expect(find.byKey(const Key('login-username-field')), findsOneWidget);
  });
}
