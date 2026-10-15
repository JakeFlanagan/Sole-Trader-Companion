import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_config.dart';
import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/auth_api.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';
import 'package:stc_frontend_flutter/features/auth/login_screen.dart';

import '../../data/repositories/auth_repository_test.dart' show FakeAuthApi, FakeTokenStorage;

Widget wrap(Widget child, {required FakeAuthApi api, required FakeTokenStorage storage}) {
  return ProviderScope(
    overrides: [
      authApiProvider.overrideWithValue(api),
      tokenStorageProvider.overrideWithValue(storage),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('submitting valid credentials calls AuthRepository.login', (tester) async {
    final api = FakeAuthApi()..nextTokenPair = const TokenPair(accessToken: 'a', refreshToken: 'r');
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const LoginScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('login-username-field')), 'alice');
    await tester.enterText(find.byKey(const Key('login-password-field')), 'password123');
    await tester.pump();
    await tester.tap(find.byKey(const Key('login-submit-button')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('login'));
    expect(api.callArgs.single['username'], 'alice');
    expect(api.callArgs.single['password'], 'password123');
  });

  testWidgets('a failed login shows the backend error message', (tester) async {
    final api = FakeAuthApi()..nextError = const ApiException('invalid username or password', statusCode: 401);
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const LoginScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('login-username-field')), 'alice');
    await tester.enterText(find.byKey(const Key('login-password-field')), 'wrong');
    await tester.pump();
    await tester.tap(find.byKey(const Key('login-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('invalid username or password'), findsOneWidget);
  });

  testWidgets('submit button is disabled while username or password is empty', (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const LoginScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(find.byKey(const Key('login-submit-button')));
    expect(button.onPressed, isNull);
  });

  testWidgets('the gear icon opens the connection dialog pre-filled with the current server', (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const LoginScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    // The gear sits under the card, below the fold on a short screen.
    await tester.ensureVisible(find.byKey(const Key('login-connection-gear-button')));
    await tester.tap(find.byKey(const Key('login-connection-gear-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('connection-url-field')), findsOneWidget);
    expect(find.text(defaultApiBaseUrl), findsOneWidget);
  });

  testWidgets('the footer shows which server the app is connected to', (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const LoginScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    expect(find.textContaining('localhost'), findsOneWidget);
  });
}
