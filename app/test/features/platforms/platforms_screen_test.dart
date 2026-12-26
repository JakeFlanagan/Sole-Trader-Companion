import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/platforms_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/settings_repository.dart';
import 'package:stc_frontend_flutter/features/platforms/platforms_screen.dart';

import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../../data/repositories/platforms_repository_test.dart' show FakePlatformsApi;
import '../../data/repositories/settings_repository_test.dart' show FakeSettingsApi;

Widget wrap({required AppDatabase db, required FakePlatformsApi api}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      platformsApiProvider.overrideWithValue(api),
      settingsApiProvider.overrideWithValue(FakeSettingsApi()),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ],
    child: const MaterialApp(home: PlatformsScreen()),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  testWidgets('shows the empty state with no platform activity', (tester) async {
    await tester.pumpWidget(wrap(db: db, api: FakePlatformsApi()));
    await tester.pumpAndSettle();

    expect(find.text('No platform activity yet.'), findsOneWidget);
  });

  testWidgets('renders a stat card and table row per active platform', (tester) async {
    final api = FakePlatformsApi()
      ..nextList = [
        {'platform': 'Vinted', 'revenue': 80.0, 'profit': 60.0, 'sold_count': 4, 'paid_count': 4},
      ];

    await tester.pumpWidget(wrap(db: db, api: api));
    await tester.pumpAndSettle();

    expect(find.text('Vinted'), findsWidgets);
    // £80.00 legitimately appears twice - once in the stat card, once in
    // the breakdown table's own Revenue column.
    expect(find.text('£80.00'), findsNWidgets(2));
  });
}
