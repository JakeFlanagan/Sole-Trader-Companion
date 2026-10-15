import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:stc_frontend_flutter/app/app_drawer.dart';
import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/remote/tab_scoped_storage.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;

import '../data/repositories/auth_repository_test.dart' show FakeAuthApi, FakeTokenStorage;
import '../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;

/// A tab that already has a database selected, as one restored from
/// sessionStorage after a reload would.
class _TabOn implements TabScopedStorage {
  const _TabOn(this.name);

  final String name;

  @override
  String? read(String key) => name;

  @override
  void write(String key, String? value) {}
}

Widget wrap({
  required FakeDatabasesApi databasesApi,
  required FakeAuthApi authApi,
  required FakeTokenStorage tokenStorage,
  required AppDatabase db,
  TabScopedStorage? tabStorage,
}) {
  return ProviderScope(
    overrides: [
      databasesApiProvider.overrideWithValue(databasesApi),
      authApiProvider.overrideWithValue(authApi),
      tokenStorageProvider.overrideWithValue(tokenStorage),
      appDatabaseProvider.overrideWithValue(db),
      if (tabStorage != null) tabScopedStorageProvider.overrideWithValue(tabStorage),
    ],
    child: MaterialApp.router(
      routerConfig: GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Dashboard')),
              drawer: const AppDrawer(),
              body: const Text('Dashboard body'),
            ),
          ),
          GoRoute(
            path: '/items',
            builder: (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Inventory')),
              drawer: const AppDrawer(),
              body: const Text('Inventory body'),
            ),
          ),
          GoRoute(
            path: '/databases',
            builder: (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Databases')),
              drawer: const AppDrawer(),
              body: const Text('Databases body'),
            ),
          ),
          GoRoute(
            path: '/login',
            builder: (context, state) => const Scaffold(body: Text('Login body')),
          ),
        ],
      ),
    ),
  );
}

/// The drawer now lists 11 destinations plus a header - taller than the
/// test surface's default viewport, so `ListView` only builds the entries
/// currently in view (same laziness as any real scrollable list). Scrolls
/// the drawer's own `Scrollable` until [key] is built and hit-testable,
/// rather than assuming every drawer item is already on screen.
Future<void> scrollDrawerUntilVisible(WidgetTester tester, Key key) async {
  await tester.scrollUntilVisible(
    find.byKey(key),
    200,
    scrollable: find.descendant(of: find.byType(Drawer), matching: find.byType(Scrollable)).first,
  );
}

/// Widens the test surface so every drawer destination - plus its pinned
/// Settings/Logout footer - fits without scrolling. `scrollUntilVisible`
/// only guarantees a widget is *partially* on screen, which is enough to
/// build it but not always enough to reliably hit-test a tap right at the
/// boundary with the fixed footer below it.
void useTallTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('shows the active database name in the header', (tester) async {
    useTallTestViewport(tester);
    final databasesApi = FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    await tester.pumpWidget(wrap(databasesApi: databasesApi, authApi: FakeAuthApi(), tokenStorage: FakeTokenStorage(), db: db));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Active DB: clearout'), findsOneWidget);
  });

  testWidgets('shows the database THIS tab is on, not whatever another tab switched the account to', (tester) async {
    // The reported bug: two tabs, same account. Tab two switches to
    // 'test', which also moves the server's shared .active_db marker. Tab
    // one, which is on 'personal', then reads that marker and claims to be
    // on 'test' - while every screen under it goes on reading 'personal'.
    // The header the tab sends and the name it displays have to be the
    // same thing or the UI is simply lying about which data you are
    // looking at.
    useTallTestViewport(tester);
    final databasesApi = FakeDatabasesApi()
      ..nextList = const DatabasesListResult(databases: ['personal', 'test'], active: 'test');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);

    await tester.pumpWidget(wrap(
      databasesApi: databasesApi,
      authApi: FakeAuthApi(),
      tokenStorage: FakeTokenStorage(),
      db: db,
      tabStorage: const _TabOn('personal'),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Active DB: personal'), findsOneWidget);
    expect(find.text('Active DB: test'), findsNothing,
        reason: "that is the account's default for a NEW tab, not this tab's database");
  });

  testWidgets('tapping Stock navigates to /items and closes the drawer', (tester) async {
    useTallTestViewport(tester);
    final databasesApi = FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    await tester.pumpWidget(wrap(databasesApi: databasesApi, authApi: FakeAuthApi(), tokenStorage: FakeTokenStorage(), db: db));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawer-stock')));
    await tester.pumpAndSettle();

    expect(find.text('Inventory body'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('tapping Databases navigates to /databases', (tester) async {
    useTallTestViewport(tester);
    final databasesApi = FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    await tester.pumpWidget(wrap(databasesApi: databasesApi, authApi: FakeAuthApi(), tokenStorage: FakeTokenStorage(), db: db));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await scrollDrawerUntilVisible(tester, const Key('drawer-databases'));
    await tester.tap(find.byKey(const Key('drawer-databases')));
    await tester.pumpAndSettle();

    expect(find.text('Databases body'), findsOneWidget);
  });

  testWidgets('tapping Log out clears the session', (tester) async {
    useTallTestViewport(tester);
    final databasesApi = FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');

    await tester.pumpWidget(wrap(databasesApi: databasesApi, authApi: FakeAuthApi(), tokenStorage: tokenStorage, db: db));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await scrollDrawerUntilVisible(tester, const Key('drawer-logout'));
    await tester.tap(find.byKey(const Key('drawer-logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawer-logout-confirm')));
    await tester.pumpAndSettle();

    expect(await tokenStorage.readAccessToken(), isNull);
  });

  testWidgets('logging out with unsynced changes warns, then deletes them', (tester) async {
    useTallTestViewport(tester);
    final databasesApi = FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    // An unresolved conflict: a local change the server never accepted.
    await db.syncOutboxDao.recordConflict(SyncConflictsCompanion.insert(
      resourceType: 'item',
      localId: 1,
      localPayload: '{}',
      serverPayload: '{}',
      serverVersion: 2,
      detectedAt: '2026-10-15 00:00:00',
    ));
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');

    await tester.pumpWidget(wrap(databasesApi: databasesApi, authApi: FakeAuthApi(), tokenStorage: tokenStorage, db: db));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await scrollDrawerUntilVisible(tester, const Key('drawer-logout'));
    await tester.tap(find.byKey(const Key('drawer-logout')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('logout-unsynced-warning')), findsOneWidget);
    expect(find.textContaining("1 change hasn't reached the server"), findsOneWidget);
    expect(find.text('Log out and delete'), findsOneWidget);

    await tester.tap(find.byKey(const Key('drawer-logout-confirm')));
    await tester.pumpAndSettle();

    expect(await tokenStorage.readAccessToken(), isNull);
    expect(await db.syncOutboxDao.unsentCount(), 0);
  });
}
