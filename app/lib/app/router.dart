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

/// Routes reachable WITHOUT a session. Landing on anything else while
/// unauthenticated redirects to /login.
const _publicRoutes = ['/login', '/register', '/password-reset/request', '/password-reset/confirm'];

/// Routes an authenticated user is bounced away from, because they only
/// make sense signed out.
///
/// /password-reset/confirm is deliberately NOT in here, though it is in
/// [_publicRoutes]. It carries a one-time token from an email, so it has
/// to render whatever session the browser happens to be holding: the link
/// is very often opened in a browser already signed in as somebody else,
/// which is precisely the case where you need it. Treating it as
/// signed-out-only sent the user silently to the dashboard instead, with
/// no clue the link had been ignored rather than consumed.
const _signedOutOnlyRoutes = ['/login', '/register', '/password-reset/request'];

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

/// Wraps a screen so the browser tab, and the OS window switcher on
/// desktop, read "STC - Dashboard" rather than one fixed name for every
/// page. [Title] is what actually sets `document.title` on web.
///
/// Applied per route rather than derived from the drawer's destination
/// list, because the drawer only knows the eight places it links to - the
/// item editor, the login screen and the reset-link screen all need a
/// title and none of them appear there.
Widget _titled(String name, Widget child) {
  return Title(
    title: 'STC - $name',
    // Only used by Android's task switcher; the app's accent, so it is at
    // least the right colour if it ever shows up there.
    color: const Color(0xFFB8621B),
    child: child,
  );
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
      final onPublicRoute = _publicRoutes.contains(state.matchedLocation);
      final onSignedOutOnlyRoute = _signedOutOnlyRoutes.contains(state.matchedLocation);

      if (!isAuthenticated && !onPublicRoute) return '/login';
      if (isAuthenticated && onSignedOutOnlyRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => _titled('Dashboard', const DashboardScreen())),
      GoRoute(path: '/tax', builder: (context, state) => _titled('Tax', const TaxScreen())),
      GoRoute(path: '/platforms', builder: (context, state) => _titled('Platforms', const PlatformsScreen())),
      GoRoute(path: '/expenses', builder: (context, state) => _titled('Expenses', const ExpensesScreen())),
      GoRoute(path: '/calculator', builder: (context, state) => _titled('Calculator', const CalculatorScreen())),
      GoRoute(path: '/conflicts', builder: (context, state) => _titled('Conflicts', const ConflictsScreen())),
      GoRoute(path: '/databases', builder: (context, state) => _titled('Databases', const DatabasesScreen())),
      GoRoute(path: '/items', builder: (context, state) => _titled('Stock', const ItemsListScreen())),
      GoRoute(path: '/settings', builder: (context, state) => _titled('Settings', const SettingsScreen())),
      GoRoute(path: '/items/new', builder: (context, state) => _titled('New item', const ItemEditorScreen(localId: null))),
      GoRoute(
        path: '/items/:localId/edit',
        builder: (context, state) =>
            _titled('Edit item', ItemEditorScreen(localId: int.parse(state.pathParameters['localId']!))),
      ),
      GoRoute(path: '/login', builder: (context, state) => _titled('Sign in', const LoginScreen())),
      GoRoute(path: '/register', builder: (context, state) => _titled('Create account', const RegisterScreen())),
      GoRoute(
        path: '/password-reset/request',
        builder: (context, state) => _titled('Reset password', const PasswordResetRequestScreen()),
      ),
      GoRoute(
        path: '/password-reset/confirm',
        builder: (context, state) => _titled(
          'Choose a new password',
          PasswordResetConfirmScreen(token: state.uri.queryParameters['token'] ?? ''),
        ),
      ),
    ],
  );
}
