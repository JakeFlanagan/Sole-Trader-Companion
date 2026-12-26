import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/dashboard_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/settings_repository.dart';
import 'package:stc_frontend_flutter/features/dashboard/dashboard_screen.dart';

import '../../data/repositories/dashboard_repository_test.dart' show FakeStatsApi;
import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../../data/repositories/settings_repository_test.dart' show FakeSettingsApi;

Widget wrap({required AppDatabase db, required FakeStatsApi statsApi}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      statsApiProvider.overrideWithValue(statsApi),
      settingsApiProvider.overrideWithValue(FakeSettingsApi()),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ],
    child: const MaterialApp(home: DashboardScreen()),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  testWidgets('renders headline stat cards from /stats', (tester) async {
    final statsApi = FakeStatsApi()
      ..nextStats = {
        'paid_total': 250, 'paid_profit': 100, 'paid_count': 3,
        'pending_total': 0, 'pending_count': 0, 'listed_total': 0, 'listed_count': 0,
        'return_count': 0, 'refunded_count': 0, 'reimbursed_total': 0, 'unreimbursed_total': 0,
        'needs_description': [], 'needs_photos': [], 'needs_packing': [],
        'upcoming_deadlines': [], 'listed_items': [], 'monthly_trend': [],
      };

    await tester.pumpWidget(wrap(db: db, statsApi: statsApi));
    await tester.pumpAndSettle();

    expect(find.text('£250.00'), findsOneWidget);
    expect(find.text('Nothing outstanding'), findsOneWidget);
  });

  testWidgets('a fetch failure with no cache shows the error state without crashing', (tester) async {
    final statsApi = FakeStatsApi()..nextError = Exception('offline');

    await tester.pumpWidget(wrap(db: db, statsApi: statsApi));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dashboard-refresh-button')), findsOneWidget);
  });
}
