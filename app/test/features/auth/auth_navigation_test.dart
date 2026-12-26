import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/app/router.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';

import '../../data/repositories/auth_repository_test.dart' show FakeAuthApi, FakeTokenStorage;

// context.go() requires a real GoRouter in the widget tree (not just a plain
// MaterialApp), so these tests pump the actual router the same way
// test/app/router_test.dart does, rather than the MaterialApp(home: ...)
// wrapper used by the individual screen tests.
Widget wrap({required FakeAuthApi api, required FakeTokenStorage storage}) {
  return ProviderScope(
    overrides: [
      authApiProvider.overrideWithValue(api),
      tokenStorageProvider.overrideWithValue(storage),
    ],
    child: Consumer(
      builder: (context, ref, _) => MaterialApp.router(routerConfig: buildRouter(ref)),
    ),
  );
}

void main() {
  testWidgets("tapping 'Create an account' on LoginScreen navigates to RegisterScreen", (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage(); // unauthenticated -> lands on /login

    await tester.pumpWidget(wrap(api: api, storage: storage));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-username-field')), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-register-link')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('register-username-field')), findsOneWidget);
  });

  testWidgets("tapping 'Forgot password?' on LoginScreen navigates to PasswordResetRequestScreen", (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(api: api, storage: storage));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-username-field')), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-forgot-password-link')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reset-request-username-field')), findsOneWidget);
  });

  testWidgets("tapping 'Back to login' on RegisterScreen navigates to LoginScreen", (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(api: api, storage: storage));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-username-field')), findsOneWidget);

    // Navigate to RegisterScreen via the login link
    await tester.tap(find.byKey(const Key('login-register-link')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('register-username-field')), findsOneWidget);

    // Tap the back-to-login link
    await tester.tap(find.byKey(const Key('register-login-link')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login-username-field')), findsOneWidget);
  });

  testWidgets("tapping 'Back to login' on PasswordResetRequestScreen navigates to LoginScreen", (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(api: api, storage: storage));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-username-field')), findsOneWidget);

    // Navigate to PasswordResetRequestScreen via the forgot password link
    await tester.tap(find.byKey(const Key('login-forgot-password-link')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reset-request-username-field')), findsOneWidget);

    // Tap the back-to-login link
    await tester.tap(find.byKey(const Key('reset-request-back-to-login-link')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login-username-field')), findsOneWidget);
  });
}
