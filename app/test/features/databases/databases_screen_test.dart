import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/app/router.dart';
import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/remote/tab_scoped_storage.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/features/databases/databases_screen.dart';

import '../../app/app_drawer_test.dart' show scrollDrawerUntilVisible, useTallTestViewport;
import '../../data/repositories/auth_repository_test.dart' show FakeAuthApi, FakeTokenStorage;
import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;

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

AppDatabase _memoryDb() => AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));

// DatabasesScreen's Scaffold always builds its `drawer: const AppDrawer()`
// into the tree (Drawer visibility is a positioning concern, not a build
// one) - AppDrawer watches conflictsListProvider, which needs a real
// appDatabaseProvider override same as every other screen-level widget test
// in this app, or it reaches for path_provider (no platform-channel
// implementation in the widget-test environment) and never settles.
Widget wrap(Widget child, {required FakeDatabasesApi api, required AppDatabase db, TabScopedStorage? tabStorage}) {
  return ProviderScope(
    overrides: [
      databasesApiProvider.overrideWithValue(api),
      appDatabaseProvider.overrideWithValue(db),
      if (tabStorage != null) tabScopedStorageProvider.overrideWithValue(tabStorage),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('shows the empty state for a user with no databases yet', (tester) async {
    final api = FakeDatabasesApi();
    final db = _memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(wrap(const DatabasesScreen(), api: api, db: db));
    await tester.pumpAndSettle();

    expect(find.text('No databases yet. Create one to get started.'), findsOneWidget);
  });

  testWidgets('ticks the database THIS tab is on, not the one another tab made active', (tester) async {
    // Same bug as the drawer header. data.active is the server's per-user
    // marker, shared by every tab the account has open, so a tab that had
    // made its own choice ticked whichever database some other tab
    // switched to last. Tapping it would then have been a no-op, because
    // the row for the database you were actually on was the tappable one.
    final api = FakeDatabasesApi()
      ..nextList = const DatabasesListResult(databases: ['personal', 'test'], active: 'test');
    final db = _memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(wrap(
      const DatabasesScreen(),
      api: api,
      db: db,
      tabStorage: const _TabOn('personal'),
    ));
    await tester.pumpAndSettle();

    final tick = find.byKey(const Key('databases-active-indicator'));
    expect(tick, findsOneWidget);
    expect(
      find.ancestor(of: tick, matching: find.byKey(const Key('databases-item-personal'))),
      findsOneWidget,
      reason: "the tick belongs on this tab's database, not the account default",
    );
  });

  testWidgets('lists databases and marks the active one', (tester) async {
    final api = FakeDatabasesApi()
      ..nextList = const DatabasesListResult(databases: ['clearout', 'sole_trader'], active: 'clearout');
    final db = _memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(wrap(const DatabasesScreen(), api: api, db: db));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('databases-item-clearout')), findsOneWidget);
    expect(find.byKey(const Key('databases-item-sole_trader')), findsOneWidget);
    expect(find.byKey(const Key('databases-active-indicator')), findsOneWidget);
    // the active database gets no delete button (must switch away first,
    // matching the backend's own "cannot delete active database" rule)
    expect(find.byKey(const Key('databases-delete-clearout')), findsNothing);
    expect(find.byKey(const Key('databases-delete-sole_trader')), findsOneWidget);
  });

  testWidgets('tapping a non-active database switches to it', (tester) async {
    final api = FakeDatabasesApi()
      ..nextList = const DatabasesListResult(databases: ['clearout', 'sole_trader'], active: 'clearout');
    final db = _memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(wrap(const DatabasesScreen(), api: api, db: db));
    await tester.pumpAndSettle();

    api.nextActiveName = 'sole_trader';
    api.nextList = const DatabasesListResult(databases: ['clearout', 'sole_trader'], active: 'sole_trader');

    await tester.tap(find.byKey(const Key('databases-item-sole_trader')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('switchTo'));
    expect(api.nameArgs, contains('sole_trader'));
    expect(find.byKey(const Key('databases-delete-clearout')), findsOneWidget);
  });

  testWidgets('creating a database prompts for a name then calls the API', (tester) async {
    final api = FakeDatabasesApi();
    final db = _memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(wrap(const DatabasesScreen(), api: api, db: db));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('databases-create-button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('databases-create-name-field')), 'New Shop');
    api.nextCreatedName = 'new_shop';
    api.nextList = const DatabasesListResult(databases: ['new_shop'], active: 'new_shop');
    await tester.tap(find.byKey(const Key('databases-create-confirm-button')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('create'));
    expect(api.nameArgs, contains('New Shop'));
  });

  testWidgets('deleting a non-active database asks for confirmation then calls the API', (tester) async {
    final api = FakeDatabasesApi()
      ..nextList = const DatabasesListResult(databases: ['clearout', 'old_db'], active: 'clearout');
    final db = _memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(wrap(const DatabasesScreen(), api: api, db: db));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('databases-delete-old_db')));
    await tester.pumpAndSettle();

    api.nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
    await tester.tap(find.byKey(const Key('databases-delete-confirm-button')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('delete'));
    expect(api.nameArgs, contains('old_db'));
    expect(find.byKey(const Key('databases-item-old_db')), findsNothing);
  });

  testWidgets('a mutation failure after a successful load shows a SnackBar without losing the list', (tester) async {
    final api = FakeDatabasesApi()
      ..nextList = const DatabasesListResult(databases: ['clearout', 'old_db'], active: 'clearout');
    final db = _memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(wrap(const DatabasesScreen(), api: api, db: db));
    await tester.pumpAndSettle();

    // data has now loaded once - state.value will never be null again, even
    // on a later error (Riverpod retains the previous value via
    // AsyncError.copyWithPrevious), so the inline error branch can't fire.
    api.nextError = const ApiException('Cannot delete: in use.', statusCode: 409);

    await tester.tap(find.byKey(const Key('databases-delete-old_db')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('databases-delete-confirm-button')));
    await tester.pump(); // let the mutation's error settle
    await tester.pump(); // SnackBar entrance animation

    expect(find.text('Cannot delete: in use.'), findsOneWidget);
    // the list underneath is still showing - the error didn't wipe the data.
    expect(find.byKey(const Key('databases-item-clearout')), findsOneWidget);
    expect(find.byKey(const Key('databases-item-old_db')), findsOneWidget);
  });

  testWidgets('a load failure shows the backend error message', (tester) async {
    final api = FakeDatabasesApi()..nextError = const ApiException('Network error - check your connection and try again.');
    final db = _memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(wrap(const DatabasesScreen(), api: api, db: db));
    await tester.pumpAndSettle();

    expect(find.text('Network error - check your connection and try again.'), findsOneWidget);
  });

  testWidgets('navigating to Databases via the drawer shows the Databases screen', (tester) async {
    useTallTestViewport(tester);
    final api = FakeDatabasesApi();
    final db = _memoryDb();
    addTearDown(db.close);
    final authApi = FakeAuthApi();
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authApiProvider.overrideWithValue(authApi),
          tokenStorageProvider.overrideWithValue(tokenStorage),
          databasesApiProvider.overrideWithValue(api),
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
    await scrollDrawerUntilVisible(tester, const Key('drawer-databases'));
    await tester.tap(find.byKey(const Key('drawer-databases')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('databases-menu-button')), findsOneWidget);
  });
}
