import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/auth_api.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';
import 'package:stc_frontend_flutter/features/auth/register_screen.dart';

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
  testWidgets('submitting valid details calls AuthRepository.register with no email when left blank', (tester) async {
    final api = FakeAuthApi()..nextTokenPair = const TokenPair(accessToken: 'a', refreshToken: 'r');
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const RegisterScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('register-username-field')), 'newuser');
    await tester.enterText(find.byKey(const Key('register-password-field')), 'password123');
    await tester.pump();
    await tester.tap(find.byKey(const Key('register-submit-button')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('register'));
    expect(api.callArgs.single['username'], 'newuser');
    expect(api.callArgs.single['email'], isNull);
  });

  testWidgets('a 409 (username taken) shows the backend error message', (tester) async {
    final api = FakeAuthApi()..nextError = const ApiException('username already taken', statusCode: 409);
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const RegisterScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('register-username-field')), 'alice');
    await tester.enterText(find.byKey(const Key('register-password-field')), 'password123');
    await tester.pump();
    await tester.tap(find.byKey(const Key('register-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('username already taken'), findsOneWidget);
  });

  testWidgets('the gear icon opens the connection dialog', (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const RegisterScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    // The gear sits under the card, below the fold on a short screen.
    await tester.ensureVisible(find.byKey(const Key('register-connection-gear-button')));
    await tester.tap(find.byKey(const Key('register-connection-gear-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('connection-url-field')), findsOneWidget);
  });
}
