import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/settings_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/tax_repository.dart';
import 'package:stc_frontend_flutter/features/tax/tax_screen.dart';

import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../../data/repositories/settings_repository_test.dart' show FakeSettingsApi;
import '../../data/repositories/tax_repository_test.dart' show FakeTaxApi;

Widget wrap({required AppDatabase db, required FakeTaxApi taxApi}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      taxApiProvider.overrideWithValue(taxApi),
      settingsApiProvider.overrideWithValue(FakeSettingsApi()),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ],
    child: const MaterialApp(home: TaxScreen()),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    // The widget-test environment has no real platform-channel handler for
    // Clipboard.setData - without a mock, that Future never resolves at
    // all (not even an error), so the CSV-export test below would hang
    // forever waiting on it instead of failing fast or succeeding.
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
  });

  tearDown(() => db.close());

  testWidgets('shows totals from the all-time report and the empty items message', (tester) async {
    final taxApi = FakeTaxApi()
      ..nextReport = {
        'totals': {
          'revenue': 300, 'costs': 50, 'fees': 10, 'shipping': 5,
          'expenses_total': 20, 'return_shipping_total': 0, 'profit': 215, 'count': 2,
        },
        'items': <Map<String, dynamic>>[],
        'expenses': <Map<String, dynamic>>[],
        'unaccounted': <Map<String, dynamic>>[],
        'quarterly_trend': <Map<String, dynamic>>[],
      };

    await tester.pumpWidget(wrap(db: db, taxApi: taxApi));
    await tester.pumpAndSettle();

    expect(find.text('£300.00'), findsOneWidget);
    // Below the fold on the default test surface (each StatCard reserves a
    // fixed-height subtitle slot, pushing everything after the stat grid
    // further down than it used to sit) - scroll the report's ListView to
    // bring it into view before asserting on it.
    await tester.scrollUntilVisible(
      find.text('No paid items in this date range.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No paid items in this date range.'), findsOneWidget);
  });

  testWidgets('exporting CSV copies it to the clipboard and shows a confirmation', (tester) async {
    final taxApi = FakeTaxApi()
      ..nextReport = {
        'totals': {
          'revenue': 0, 'costs': 0, 'fees': 0, 'shipping': 0,
          'expenses_total': 0, 'return_shipping_total': 0, 'profit': 0, 'count': 0,
        },
        'items': <Map<String, dynamic>>[],
        'expenses': <Map<String, dynamic>>[],
        'unaccounted': <Map<String, dynamic>>[],
        'quarterly_trend': <Map<String, dynamic>>[],
      }
      ..nextCsv = 'name,amount\n';

    await tester.pumpWidget(wrap(db: db, taxApi: taxApi));
    await tester.pumpAndSettle();

    // Below the fold on the default test surface, same as the "shows
    // totals" test above - scroll it into view before tapping.
    await tester.scrollUntilVisible(
      find.byKey(const Key('tax-export-csv-button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('tax-export-csv-button')));
    // Not pumpAndSettle(): that fast-forwards straight through the
    // SnackBar's full display+dismiss animation, so by the time it returns
    // the SnackBar is already gone. One short pump is enough to let the
    // async export complete and the SnackBar's entrance animation start.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('CSV copied to clipboard.'), findsOneWidget);
  });
}
