import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/app/router.dart';
import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/auth_api.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart';
import 'package:stc_frontend_flutter/features/connection/connection_dialog.dart';
import 'package:stc_frontend_flutter/data/remote/health_check.dart';

import '../data/repositories/auth_repository_test.dart' show FakeAuthApi, FakeTokenStorage;
import '../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../data/sync/items_sync_test.dart' show FakeItemsApi;
import '../features/connection/connection_dialog_test.dart' show FakeServerConfigStorage;
import 'app_drawer_test.dart' show scrollDrawerUntilVisible, useTallTestViewport;

void main() {
  testWidgets(
    'from login: reach Dashboard, Stock, Databases, and Settings via the drawer, '
    'change the server connection, and land back on login - all without an app restart',
    (tester) async {
      useTallTestViewport(tester);
      final authApi = FakeAuthApi()..nextTokenPair = const TokenPair(accessToken: 'a', refreshToken: 'r');
      final tokenStorage = FakeTokenStorage();
      final databasesApi = FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
      final serverConfigStorage = FakeServerConfigStorage();
      // The real appDatabaseProvider opens a native SQLite file via
      // path_provider, which has no platform-channel implementation in the
      // widget-test environment; ItemsListScreen (reached via the drawer's
      // Stock destination) watches a StreamProvider backed by that database,
      // so without this override its perpetual loading spinner keeps
      // scheduling frames and pumpAndSettle() never converges. itemsApiProvider
      // is overridden alongside it so the screen's sync-on-open doesn't reach
      // for a real Dio client either - the same pairing router_test.dart's
      // "real router" group already uses for this exact screen.
      final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
      addTearDown(db.close);
      final itemsApi = FakeItemsApi();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authApiProvider.overrideWithValue(authApi),
            tokenStorageProvider.overrideWithValue(tokenStorage),
            databasesApiProvider.overrideWithValue(databasesApi),
            appDatabaseProvider.overrideWithValue(db),
            itemsApiProvider.overrideWithValue(itemsApi),
            serverConfigStorageProvider.overrideWithValue(serverConfigStorage),
            healthCheckProvider.overrideWithValue((_) async => true),
          ],
          child: Consumer(
            builder: (context, ref, _) => MaterialApp.router(routerConfig: buildRouter(ref)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Log in.
      await tester.enterText(find.byKey(const Key('login-username-field')), 'alice');
      await tester.enterText(find.byKey(const Key('login-password-field')), 'password123');
      await tester.pump();
      await tester.tap(find.byKey(const Key('login-submit-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-refresh-button')), findsOneWidget);

      // Dashboard -> Stock -> back to Dashboard, all via the drawer.
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drawer-stock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('items-search-button')), findsOneWidget);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drawer-dashboard')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-refresh-button')), findsOneWidget);

      // Dashboard -> Databases via the drawer.
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await scrollDrawerUntilVisible(tester, const Key('drawer-databases'));
      await tester.tap(find.byKey(const Key('drawer-databases')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('databases-menu-button')), findsOneWidget);

      // Databases -> Settings via the drawer.
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await scrollDrawerUntilVisible(tester, const Key('drawer-settings'));
      await tester.tap(find.byKey(const Key('drawer-settings')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings-connection-edit-button')), findsOneWidget);

      // Change the server connection from Settings - this logs the user
      // out, and the router's redirect sends them to /login.
      await tester.tap(find.byKey(const Key('settings-connection-edit-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('connection-url-field')), 'https://new-server.example.com/api/v1');
      await tester.tap(find.byKey(const Key('connection-test-save-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login-username-field')), findsOneWidget);
      expect(find.textContaining('new-server.example.com'), findsOneWidget);
      expect(serverConfigStorage.saved, 'https://new-server.example.com/api/v1');
    },
  );
}
