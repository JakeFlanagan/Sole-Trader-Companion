import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stc_admin_flutter/data/remote/api_exception.dart';
import 'package:stc_admin_flutter/data/remote/auth_api.dart';
import 'package:stc_admin_flutter/data/repositories/auth_repository.dart';

import '../support/fakes.dart';

ProviderContainer _container({required FakeTokenStorage storage, required FakeAuthApi api}) {
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(storage),
      authApiProvider.overrideWithValue(api),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('an admin signs in and the session is kept', () async {
    final storage = FakeTokenStorage();
    final container = _container(storage: storage, api: FakeAuthApi());

    await container.read(authRepositoryProvider.future);
    await container.read(authRepositoryProvider.notifier).signIn(username: 'jake', password: 'pw');

    final state = container.read(authRepositoryProvider).value;
    expect(state, isA<AuthStateSignedIn>());
    expect((state as AuthStateSignedIn).username, 'jake');
    expect(state.userId, 7);
    expect(storage.refreshToken, 'refresh-for-jake');
  });

  test('a correct password on a non-admin account is refused, and its session is handed back', () async {
    // The credentials are right, so the backend has already minted a
    // token pair by the time this app decides it does not want one.
    // Leaving it live would mean every rejected sign-in quietly created a
    // session nobody is using.
    final storage = FakeTokenStorage();
    final api = FakeAuthApi(loginRole: 'user');
    final container = _container(storage: storage, api: api);

    await container.read(authRepositoryProvider.future);
    await container.read(authRepositoryProvider.notifier).signIn(username: 'sam', password: 'pw');

    final state = container.read(authRepositoryProvider);
    expect(state.hasError, isTrue);
    expect((state.error as ApiException).statusCode, 403);
    expect((state.error as ApiException).message, contains('not an administrator'));
    expect(storage.accessToken, isNull, reason: 'nothing may be stored for a refused sign-in');
    expect(api.loggedOutTokens, ['refresh-for-sam']);
  });

  test('a stored token that is not an admin does not restore a session', () async {
    // Reachable when the role was revoked while the tab was closed, or
    // when someone edited their own local storage.
    final storage = FakeTokenStorage(
      accessToken: fakeJwt(role: 'user'),
      refreshToken: 'stored-refresh',
    );
    final container = _container(storage: storage, api: FakeAuthApi());

    final state = await container.read(authRepositoryProvider.future);
    expect(state, isA<AuthStateSignedOut>());
    expect(storage.clears, 1);
  });

  test('a stored admin token restores the session without a network call', () async {
    final storage = FakeTokenStorage(
      accessToken: fakeJwt(username: 'jake', userId: 3),
      refreshToken: 'stored-refresh',
    );
    final container = _container(storage: storage, api: FakeAuthApi());

    final state = await container.read(authRepositoryProvider.future);
    expect(state, isA<AuthStateSignedIn>());
    expect((state as AuthStateSignedIn).userId, 3);
  });

  test('signing out clears the session even when the server call fails', () async {
    final storage = FakeTokenStorage(accessToken: fakeJwt(), refreshToken: 'stored-refresh');
    final api = _FailingLogoutAuthApi();
    final container = _container(storage: storage, api: api);

    await container.read(authRepositoryProvider.future);
    await container.read(authRepositoryProvider.notifier).signOut();

    expect(container.read(authRepositoryProvider).value, isA<AuthStateSignedOut>());
    expect(storage.refreshToken, isNull);
  });
}

class _FailingLogoutAuthApi extends FakeAuthApi {
  @override
  Future<void> logout({required String refreshToken}) async {
    throw const ApiException('offline');
  }
}
