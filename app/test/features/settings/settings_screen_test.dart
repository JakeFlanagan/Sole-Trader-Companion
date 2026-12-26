import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/api_config.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/remote/health_check.dart';
import 'package:stc_frontend_flutter/data/repositories/auth_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/settings_repository.dart';
import 'package:stc_frontend_flutter/features/connection/connection_dialog.dart';
import 'package:stc_frontend_flutter/features/settings/settings_screen.dart';

import '../../data/repositories/auth_repository_test.dart' show FakeAuthApi, FakeTokenStorage;
import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../../data/repositories/settings_repository_test.dart' show FakeSettingsApi;
import '../connection/connection_dialog_test.dart' show FakeServerConfigStorage;

Widget wrap({
  required FakeTokenStorage tokenStorage,
  required FakeServerConfigStorage storage,
  required HealthCheckFn healthCheck,
  required AppDatabase db,
  FakeSettingsApi? settingsApi,
}) {
  return ProviderScope(
    overrides: [
      authApiProvider.overrideWithValue(FakeAuthApi()),
      tokenStorageProvider.overrideWithValue(tokenStorage),
      serverConfigStorageProvider.overrideWithValue(storage),
      healthCheckProvider.overrideWithValue(healthCheck),
      appDatabaseProvider.overrideWithValue(db),
      settingsApiProvider.overrideWithValue(settingsApi ?? FakeSettingsApi()),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ],
    child: const MaterialApp(home: SettingsScreen()),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  testWidgets('shows the current server URL', (tester) async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');

    await tester.pumpWidget(wrap(
      tokenStorage: tokenStorage,
      storage: FakeServerConfigStorage(),
      healthCheck: (_) async => true,
      db: db,
    ));
    await tester.pumpAndSettle();

    expect(find.text(defaultApiBaseUrl), findsOneWidget);
  });

  testWidgets('editing the connection and saving logs the user out', (tester) async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');

    await tester.pumpWidget(wrap(
      tokenStorage: tokenStorage,
      storage: FakeServerConfigStorage(),
      healthCheck: (_) async => true,
      db: db,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings-connection-edit-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('connection-url-field')), 'https://new.example.com/api/v1');
    await tester.tap(find.byKey(const Key('connection-test-save-button')));
    await tester.pumpAndSettle();

    expect(await tokenStorage.readAccessToken(), isNull);
  });

  testWidgets('cancelling the connection dialog does not log the user out', (tester) async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');

    await tester.pumpWidget(wrap(
      tokenStorage: tokenStorage,
      storage: FakeServerConfigStorage(),
      healthCheck: (_) async => true,
      db: db,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings-connection-edit-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('connection-close-button')));
    await tester.pumpAndSettle();

    expect(await tokenStorage.readAccessToken(), 'a');
  });

  testWidgets('shows the platform fee sections and saves an edited currency symbol', (tester) async {
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final settingsApi = FakeSettingsApi()
      ..nextGet = {
        'account_type': 'personal',
        'currency_symbol': '£',
        'deadstock_enabled': true,
        'deadstock_days': 14,
        'platform_fees': {
          'Vinted': {'percent': 0, 'fixed': 0},
        },
        'shipping_rates': <String, dynamic>{},
        'version': 1,
      }
      ..nextUpdateResult = {'ok': true, 'version': 2};

    await tester.pumpWidget(wrap(
      tokenStorage: tokenStorage,
      storage: FakeServerConfigStorage(),
      healthCheck: (_) async => true,
      db: db,
      settingsApi: settingsApi,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings-section-thresholds')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('settings-currency-symbol-field')), r'$');
    // The new Theme section (design-parity work) pushes Save below the
    // default test viewport - scroll it into view first (see the drawer's
    // identical fix for the same class of issue). ensureVisible() alone
    // didn't move the scroll position here (likely because the ExpansionTile
    // above it was still mid-expand-animation at that exact frame), so
    // scroll explicitly by dragging the list instead.
    await tester.dragUntilVisible(
      find.byKey(const Key('settings-save-button')),
      find.byType(ListView).first,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-save-button')));
    await tester.pumpAndSettle();

    expect(settingsApi.calls, contains('update'));
  });
}
