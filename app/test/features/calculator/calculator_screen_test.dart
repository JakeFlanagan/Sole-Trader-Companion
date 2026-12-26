import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/settings_repository.dart';
import 'package:stc_frontend_flutter/features/calculator/calculator_screen.dart';

import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../../data/repositories/settings_repository_test.dart' show FakeSettingsApi;

String cellText(WidgetTester tester, String key) =>
    tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

String readOnlyCellText(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

Widget wrap({required AppDatabase db, required FakeSettingsApi settingsApi}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      settingsApiProvider.overrideWithValue(settingsApi),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ],
    child: const MaterialApp(home: CalculatorScreen()),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  testWidgets('Vinted: buyer pays price + 5% + £0.70 Buyer Protection Fee, seller nets the typed price', (tester) async {
    // Mirrors calculator.js's buyerProtectionFee('Vinted', p) = p * 0.05 + 0.70
    // - Vinted has no seller-side platform fee at all (percent/fixed both 0),
    // so with the "cover fee" toggle off (default), You net == the typed
    // price exactly, and Item total/Inc. postage are both just that price
    // plus Vinted's Buyer Protection Fee (billed to the buyer, not deducted
    // from the seller) - they coincide here because postage is £0.
    final settingsApi = FakeSettingsApi()
      ..nextGet = {
        'currency_symbol': '£',
        'platform_fees': {
          'Vinted': {'percent': 0, 'fixed': 0},
        },
        'shipping_rates': <String, dynamic>{},
        'version': 1,
      };

    await tester.pumpWidget(wrap(db: db, settingsApi: settingsApi));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('calculator-price-field')), '100');
    await tester.pump();

    expect(cellText(tester, 'calculator-cell-Vinted-net'), '£100.00');
    // Item total & Inc. postage: 100 + 100*0.05 + 0.70 (postage is £0, so they coincide)
    expect(cellText(tester, 'calculator-cell-Vinted-itemTotal'), '£105.70');
    expect(readOnlyCellText(tester, 'calculator-cell-Vinted-incPostage'), '£105.70');
  });

  testWidgets('covering the platform fee makes the seller net less than the typed price', (tester) async {
    // eBay business-account fee: 12.8% + £0.40, with "I'll cover the fee" ON
    // -> net = price - (price*0.128 + 0.40). No Buyer Protection Fee for
    // eBay unless business-fee-relevant math kicks in - kept out of this
    // test by using Vinted-free settings so only eBay's own fee applies to
    // the buyer price, whose own Buyer Protection Fee also then applies
    // (eBay always charges it) - assert only the net figure, which isolates
    // just the fee-cover toggle's effect.
    final settingsApi = FakeSettingsApi()
      ..nextGet = {
        'currency_symbol': '£',
        'platform_fees': {
          'eBay': {'percent': 12.8, 'fixed': 0.40},
        },
        'shipping_rates': <String, dynamic>{},
        'version': 1,
      };

    await tester.pumpWidget(wrap(db: db, settingsApi: settingsApi));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('calculator-price-field')), '100');
    await tester.pump();
    await tester.tap(find.text('Buyer pays this'));
    await tester.pump();

    // net = 100 - (100*0.128 + 0.40) = 100 - 13.20 = 86.80
    expect(cellText(tester, 'calculator-cell-eBay-net'), '£86.80');
  });
}
