import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:stc_frontend_flutter/app/router.dart';
import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/auth_api.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/settings_repository.dart';

import '../data/repositories/auth_repository_test.dart' show FakeAuthApi, FakeTokenStorage;
import '../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../data/repositories/settings_repository_test.dart' show FakeSettingsApi;
import '../data/sync/items_sync_test.dart' show FakeItemsApi;
import 'app_drawer_test.dart' show scrollDrawerUntilVisible, useTallTestViewport;

void main() {
  testWidgets('an unauthenticated user landing on / is redirected to /login', (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage(); // no stored session

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authApiProvider.overrideWithValue(api),
          tokenStorageProvider.overrideWithValue(storage),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(routerConfig: buildRouter(ref)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // LoginScreen renders "Log in" both as its AppBar title and its submit
    // button label, so find.text('Log in') is ambiguous (finds 2 widgets).
    // The username field key is unique to LoginScreen and unambiguously
    // proves we landed there.
    expect(find.byKey(const Key('login-username-field')), findsOneWidget);
  });

  testWidgets('an authenticated user (restored session) landing on / sees Dashboard', (tester) async {
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();
    await storage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authApiProvider.overrideWithValue(api),
          tokenStorageProvider.overrideWithValue(storage),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(routerConfig: buildRouter(ref)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dashboard-refresh-button')), findsOneWidget);
  });

  testWidgets('an authenticated user opening a reset link sees the reset screen, not the Dashboard', (tester) async {
    // A reset link is opened in whatever browser the user has to hand, and
    // that browser is very often already signed in - to a different account
    // than the one being reset. Bouncing to / there loses the token with no
    // visible failure, which is how this was found: an admin reset link
    // opened in a session belonging to another user just showed a dashboard.
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();
    await storage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);

    // Built once and reused: the Consumer rebuilds on every auth transition,
    // and a fresh GoRouter each time would reset navigation mid-test.
    GoRouter? router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authApiProvider.overrideWithValue(api),
          tokenStorageProvider.overrideWithValue(storage),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router ??= buildRouter(ref);
            return MaterialApp.router(routerConfig: router!);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dashboard-refresh-button')), findsOneWidget);

    router!.go('/password-reset/confirm?token=a-token-from-an-email');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reset-confirm-password-field')), findsOneWidget);
    expect(find.byKey(const Key('dashboard-refresh-button')), findsNothing);
  });

  testWidgets('each route sets its own document title', (tester) async {
    // The browser tab and the desktop window switcher read this. One fixed
    // title for every page makes a pinned tab useless and a window list
    // unreadable once more than one page is open.
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();
    await storage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);

    GoRouter? router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authApiProvider.overrideWithValue(api),
          tokenStorageProvider.overrideWithValue(storage),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router ??= buildRouter(ref);
            return MaterialApp.router(routerConfig: router!);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    Finder titled(String title) =>
        find.byWidgetPredicate((w) => w is Title && w.title == title);

    expect(titled('STC - Dashboard'), findsOneWidget);

    router!.go('/tax');
    await tester.pumpAndSettle();
    expect(titled('STC - Tax'), findsOneWidget);
    expect(titled('STC - Dashboard'), findsNothing);

    router!.go('/databases');
    await tester.pumpAndSettle();
    expect(titled('STC - Databases'), findsOneWidget);
  });

  testWidgets('logging in from /login navigates to Dashboard', (tester) async {
    final api = FakeAuthApi()..nextTokenPair = const TokenPair(accessToken: 'a', refreshToken: 'r');
    final storage = FakeTokenStorage();
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authApiProvider.overrideWithValue(api),
          tokenStorageProvider.overrideWithValue(storage),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(routerConfig: buildRouter(ref)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('login-username-field')), 'alice');
    await tester.enterText(find.byKey(const Key('login-password-field')), 'password123');
    await tester.pump();
    await tester.tap(find.byKey(const Key('login-submit-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dashboard-refresh-button')), findsOneWidget);
  });

  testWidgets('tapping Log out in the drawer navigates back to /login', (tester) async {
    useTallTestViewport(tester);
    final api = FakeAuthApi();
    final storage = FakeTokenStorage();
    await storage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authApiProvider.overrideWithValue(api),
          tokenStorageProvider.overrideWithValue(storage),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(routerConfig: buildRouter(ref)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dashboard-refresh-button')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await scrollDrawerUntilVisible(tester, const Key('drawer-logout'));
    await tester.tap(find.byKey(const Key('drawer-logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawer-logout-confirm')));
    await tester.pumpAndSettle();

    // See the comment on the first test above re: why 'Log in' text alone
    // is ambiguous on LoginScreen.
    expect(find.byKey(const Key('login-username-field')), findsOneWidget);
  });

  // These two tests exercise the real buildRouter(ref) - the exact gap the
  // original bug slipped through. ItemsListScreen/HomeScreen reach the
  // Inventory list and the Item Editor via context.go(...), which *replaces*
  // the whole page stack rather than pushing onto it. The item_editor_screen
  // unit tests host the editor directly in a bare MaterialApp (an implicit
  // Navigator with no GoRouter at all), so they never exercised this stack
  // shape and never caught that ItemEditorScreen._save()'s post-save
  // navigation call threw `GoError: There is nothing to pop` once the editor
  // was actually reached by navigating there for real.
  group('real router: Item Editor Save navigates back to Inventory', () {
    Future<AppDatabase> pumpSignedInToInventory(
      WidgetTester tester, {
      required AppDatabase db,
      required FakeItemsApi itemsApi,
      required FakeDatabasesApi databasesApi,
    }) async {
      final authApi = FakeAuthApi();
      final storage = FakeTokenStorage();
      await storage.saveTokens(accessToken: 'a', refreshToken: 'r');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authApiProvider.overrideWithValue(authApi),
            tokenStorageProvider.overrideWithValue(storage),
            appDatabaseProvider.overrideWithValue(db),
            itemsApiProvider.overrideWithValue(itemsApi),
            databasesApiProvider.overrideWithValue(databasesApi),
            settingsApiProvider.overrideWithValue(FakeSettingsApi()),
          ],
          child: Consumer(
            builder: (context, ref, _) => MaterialApp.router(routerConfig: buildRouter(ref)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-refresh-button')), findsOneWidget);

      // Home -> Inventory, via the drawer (this hop is itself a top-level
      // destination reached from Home, not "back" behaviour - the bug this
      // whole plan fixes is specifically about how the *editor* is reached
      // and left, covered by the tests below).
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drawer-stock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('items-search-button')), findsOneWidget);

      return db;
    }

    testWidgets('create: FAB -> fill name -> Save lands back on Inventory with the new item visible', (tester) async {
      final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
      addTearDown(db.close);
      final itemsApi = FakeItemsApi();
      final databasesApi = FakeDatabasesApi()
        ..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');

      await pumpSignedInToInventory(tester, db: db, itemsApi: itemsApi, databasesApi: databasesApi);

      await tester.tap(find.byKey(const Key('items-add-button')));
      await tester.pumpAndSettle();
      expect(find.text('New item'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('item-editor-name-field')), 'Brand New Item');
      await tester.ensureVisible(find.byKey(const Key('item-editor-save-button')));
      await tester.tap(find.byKey(const Key('item-editor-save-button')));
      await tester.pumpAndSettle();

      // No uncaught GoError left the app stranded mid-navigation: we're
      // back on Inventory, and the newly-created item is visible in it.
      expect(find.byKey(const Key('items-search-button')), findsOneWidget);
      expect(find.text('Brand New Item'), findsOneWidget);
    });

    testWidgets('edit: tap item -> change name -> Save lands back on Inventory with the updated name visible', (tester) async {
      final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
      addTearDown(db.close);
      final localId = await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
        databaseName: 'clearout',
        name: 'Original Name',
        createdAt: '2026-01-01 00:00:00',
        updatedAt: '2026-01-01 00:00:00',
      ));
      final itemsApi = FakeItemsApi();
      final databasesApi = FakeDatabasesApi()
        ..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');

      await pumpSignedInToInventory(tester, db: db, itemsApi: itemsApi, databasesApi: databasesApi);

      await tester.tap(find.byKey(Key('items-item-$localId')));
      await tester.pumpAndSettle();
      expect(find.text('Edit item'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('item-editor-name-field')), 'Updated Name');
      await tester.ensureVisible(find.byKey(const Key('item-editor-save-button')));
      await tester.tap(find.byKey(const Key('item-editor-save-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('items-search-button')), findsOneWidget);
      expect(find.text('Updated Name'), findsOneWidget);
    });
  });
}
