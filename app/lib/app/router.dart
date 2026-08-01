import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/conflicts_repository.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/databases_repository.dart';
import '../data/repositories/expenses_repository.dart';
import '../data/repositories/items_repository.dart';
import '../data/repositories/platforms_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/tax_repository.dart';
import '../data/repositories/templates_repository.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/password_reset_confirm_screen.dart';
import '../features/auth/password_reset_request_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/calculator/calculator_screen.dart';
import '../features/conflicts/conflicts_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/databases/databases_screen.dart';
import '../features/expenses/expenses_screen.dart';
import '../features/items/item_editor_screen.dart';
import '../features/items/items_list_screen.dart';
import '../features/platforms/platforms_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/tax/tax_screen.dart';

const _authRoutes = ['/login', '/register', '/password-reset/request', '/password-reset/confirm'];

/// Bridges a Riverpod [AsyncNotifierProvider] to go_router's
/// [Listenable]-based `refreshListenable` - go_router re-evaluates
/// [GoRouter.redirect] every time this notifies, which happens on every
/// [ProviderContainer] state change we're subscribed to below.
///
/// Takes a [WidgetRef] (rather than [Ref]) because in this project's
/// Riverpod version, `WidgetRef` no longer implements `Ref` - and every
/// caller of [buildRouter] (a `ConsumerWidget.build`, or a `Consumer`
/// builder in tests) only has a `WidgetRef` available. `WidgetRef` exposes
/// the same `read`/`listen` surface used here.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(WidgetRef ref) {
    ref.listen(authRepositoryProvider, (previous, next) {
      notifyListeners();
      _invalidateUserScopedProviders(ref);
    });
  }
}

/// Every repository below is a plain (non-`autoDispose`) provider, so once
/// fetched it lives for the rest of the app process - nothing about it is
/// keyed to *which* account fetched it. [AuthState] doesn't carry a user
/// id either (`AuthStateAuthenticated` has no fields), so on a shared
/// device where one account logs out and a second logs in without the app
/// process restarting, every one of these would otherwise keep showing
/// whatever the first account had already loaded (its Databases list,
/// Inventory, settings, ...) until each screen happened to be manually
/// refreshed - a real cross-account data leak, not just a stale-cache
/// annoyance. Invalidating on every auth transition (login, register,
/// logout, and the initial session-restore alike) forces every screen to
/// refetch from the server under whichever Bearer token is now current.
void _invalidateUserScopedProviders(WidgetRef ref) {
  // Invalidated first: it's the actual local sqlite connection (see
  // AppDatabase.forAccount) every provider below reads from, keyed to
  // whichever account was current the last time it was built.
  ref.invalidate(appDatabaseProvider);
  ref.invalidate(databasesRepositoryProvider);
  ref.invalidate(itemsRepositoryProvider);
  ref.invalidate(dashboardRepositoryProvider);
  ref.invalidate(taxRepositoryProvider);
  ref.invalidate(settingsRepositoryProvider);
  ref.invalidate(templatesRepositoryProvider);
  ref.invalidate(expensesRepositoryProvider);
  ref.invalidate(conflictsRepositoryProvider);
  ref.invalidate(platformsRepositoryProvider);
}

GoRouter buildRouter(WidgetRef ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authRepositoryProvider);
      // Still resolving session-restore (Task 4's build()) - don't redirect
      // yet, the loading state itself is rendered by whichever route we're
      // already on.
      if (authState.isLoading && !authState.hasValue) return null;

      final isAuthenticated = authState.value is AuthStateAuthenticated;
      final onAuthRoute = _authRoutes.contains(state.matchedLocation);

      if (!isAuthenticated && !onAuthRoute) return '/login';
      if (isAuthenticated && onAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
      GoRoute(path: '/tax', builder: (context, state) => const TaxScreen()),
      GoRoute(path: '/platforms', builder: (context, state) => const PlatformsScreen()),
      GoRoute(path: '/expenses', builder: (context, state) => const ExpensesScreen()),
      GoRoute(path: '/calculator', builder: (context, state) => const CalculatorScreen()),
      GoRoute(path: '/conflicts', builder: (context, state) => const ConflictsScreen()),
      GoRoute(path: '/databases', builder: (context, state) => const DatabasesScreen()),
      GoRoute(path: '/items', builder: (context, state) => const ItemsListScreen()),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
      GoRoute(path: '/items/new', builder: (context, state) => const ItemEditorScreen(localId: null)),
      GoRoute(
        path: '/items/:localId/edit',
        builder: (context, state) => ItemEditorScreen(localId: int.parse(state.pathParameters['localId']!)),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(
        path: '/password-reset/request',
        builder: (context, state) => const PasswordResetRequestScreen(),
      ),
      GoRoute(
        path: '/password-reset/confirm',
        builder: (context, state) => PasswordResetConfirmScreen(
          token: state.uri.queryParameters['token'] ?? '',
        ),
      ),
    ],
  );
}
