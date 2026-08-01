import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/auth_api.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';
import 'package:stc_frontend_flutter/features/auth/password_reset_confirm_screen.dart';
import 'package:stc_frontend_flutter/features/auth/password_reset_request_screen.dart';

import '../../data/repositories/auth_repository_test.dart' show FakeAuthApi, FakeTokenStorage;

Widget wrap(Widget child, {required AuthApi api, required FakeTokenStorage storage}) {
  return ProviderScope(
    overrides: [
      authApiProvider.overrideWithValue(api),
      tokenStorageProvider.overrideWithValue(storage),
    ],
    child: MaterialApp(home: child),
  );
}

// Simulates a 2xx response whose body doesn't match the expected shape (e.g.
// `response.data['message']` isn't a String) - DioAuthApi's
// requestPasswordReset/confirmPasswordReset would throw a plain TypeError in
// that case, NOT an ApiException, since _throwApiException only ever
// runs from a `on DioException catch` clause. This fake reproduces that by
// throwing a bare TypeError directly, to prove the screens' catch clauses
// handle non-ApiException errors instead of letting them escape unhandled.
class _MalformedResponseAuthApi implements AuthApi {
  @override
  Future<TokenPair> register({required String username, required String password, String? email}) =>
      throw UnimplementedError();

  @override
  Future<TokenPair> login({required String username, required String password}) => throw UnimplementedError();

  @override
  Future<TokenPair> refresh({required String refreshToken}) => throw UnimplementedError();

  @override
  Future<void> logout({required String refreshToken}) => throw UnimplementedError();

  @override
  Future<String> requestPasswordReset({required String username}) async {
    throw TypeError();
  }

  @override
  Future<void> confirmPasswordReset({required String token, required String newPassword}) async {
    throw TypeError();
  }
}

void main() {
  testWidgets('password reset request: submitting shows the backend message', (tester) async {
    final api = FakeAuthApi()..nextMessage = 'if an account with that username has an email on file, a reset link has been sent';
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const PasswordResetRequestScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('reset-request-username-field')), 'alice');
    await tester.pump();
    await tester.tap(find.byKey(const Key('reset-request-submit-button')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('requestPasswordReset'));
    expect(find.text('if an account with that username has an email on file, a reset link has been sent'), findsOneWidget);
  });

  testWidgets('password reset confirm: submitting calls the API with token and new password', (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const PasswordResetConfirmScreen(token: 'reset-tok-123'), api: api, storage: storage));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('reset-confirm-password-field')), 'newpassword123');
    await tester.pump();
    await tester.tap(find.byKey(const Key('reset-confirm-submit-button')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('confirmPasswordReset'));
  });

  testWidgets(
      'password reset request: a malformed (non-ApiException) failure shows a generic error instead of crashing',
      (tester) async {
    final api = _MalformedResponseAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const PasswordResetRequestScreen(), api: api, storage: storage));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('reset-request-username-field')), 'alice');
    await tester.pump();
    await tester.tap(find.byKey(const Key('reset-request-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong.'), findsOneWidget);
  });

  testWidgets(
      'password reset confirm: a malformed (non-ApiException) failure shows a generic error instead of crashing',
      (tester) async {
    final api = _MalformedResponseAuthApi();
    final storage = FakeTokenStorage();

    await tester.pumpWidget(wrap(const PasswordResetConfirmScreen(token: 'reset-tok-123'), api: api, storage: storage));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('reset-confirm-password-field')), 'newpassword123');
    await tester.pump();
    await tester.tap(find.byKey(const Key('reset-confirm-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong.'), findsOneWidget);
  });
}
