import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/admin_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../features/auth/login_screen.dart';
import '../features/lockouts/lockouts_screen.dart';
import '../features/overview/overview_screen.dart';
import '../features/storage/storage_screen.dart';
import '../features/system/system_screen.dart';
import '../features/users/users_screen.dart';

/// Bridges the auth [AsyncNotifierProvider] to go_router's
/// [Listenable]-based `refreshListenable`, so signing in or out
/// re-evaluates the redirect immediately.
///
/// It also drops every loaded admin list on each auth transition. Those
/// providers are not auto-disposed, so without this a second sign-in on
/// the same machine would briefly show the first session's user list and
/// storage inventory - fetched under a token that is no longer current.
/// Harmless-looking, and the sort of thing that gets acted on.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(WidgetRef ref) {
    ref.listen(authRepositoryProvider, (previous, next) {
      notifyListeners();
      ref.invalidate(usersRepositoryProvider);
      ref.invalidate(lockoutsRepositoryProvider);
      ref.invalidate(systemRepositoryProvider);
      ref.invalidate(storageRepositoryProvider);
    });
  }
}

GoRouter buildRouter(WidgetRef ref) {
  final refreshNotifier = _AuthRefreshNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(authRepositoryProvider);
      // Still restoring a stored session - stay put rather than flashing
      // the login screen at someone who is already signed in.
      if (auth.isLoading && !auth.hasValue) return null;

      final signedIn = auth.value is AuthStateSignedIn;
      final onLogin = state.matchedLocation == '/login';
      if (!signedIn && !onLogin) return '/login';
      if (signedIn && onLogin) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const OverviewScreen()),
      GoRoute(path: '/users', builder: (context, state) => const UsersScreen()),
      GoRoute(path: '/lockouts', builder: (context, state) => const LockoutsScreen()),
      GoRoute(path: '/storage', builder: (context, state) => const StorageScreen()),
      GoRoute(path: '/system', builder: (context, state) => const SystemScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    ],
  );
}
