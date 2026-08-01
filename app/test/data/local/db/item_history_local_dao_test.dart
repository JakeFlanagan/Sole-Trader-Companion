import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  test('price history round-trips and is returned newest first', () async {
    await db.itemHistoryLocalDao.insertPriceHistory(
      LocalPriceHistoryCompanion.insert(itemLocalId: 1, price: 10, recordedAt: '2026-01-01 00:00:00'),
    );
    await db.itemHistoryLocalDao.insertPriceHistory(
      LocalPriceHistoryCompanion.insert(itemLocalId: 1, price: 15, recordedAt: '2026-01-02 00:00:00'),
    );
    await db.itemHistoryLocalDao.insertPriceHistory(
      LocalPriceHistoryCompanion.insert(itemLocalId: 2, price: 99, recordedAt: '2026-01-01 00:00:00'),
    );

    final history = await db.itemHistoryLocalDao.priceHistoryForItem(1);

    expect(history.map((h) => h.price), [15, 10]);
  });

  test('sale history round-trips full field set', () async {
    await db.itemHistoryLocalDao.insertSaleHistory(
      LocalSaleHistoryCompanion.insert(
        itemLocalId: 1,
        soldOn: const Value('Vinted'),
        buyerName: const Value('Alice'),
        salePrice: const Value(40),
        endedStatus: const Value('Sold / Paid'),
        endedAt: '2026-01-05 00:00:00',
      ),
    );

    final history = await db.itemHistoryLocalDao.saleHistoryForItem(1);

    expect(history.single.soldOn, 'Vinted');
    expect(history.single.buyerName, 'Alice');
    expect(history.single.salePrice, 40);
    expect(history.single.endedStatus, 'Sold / Paid');
  });

  test('activity log round-trips and is returned newest first', () async {
    await db.itemHistoryLocalDao.insertActivityLog(
      LocalActivityLogCompanion.insert(itemLocalId: 1, note: 'Item created', createdAt: '2026-01-01 00:00:00'),
    );
    await db.itemHistoryLocalDao.insertActivityLog(
      LocalActivityLogCompanion.insert(itemLocalId: 1, note: 'Status: Sold', createdAt: '2026-01-02 00:00:00'),
    );

    final log = await db.itemHistoryLocalDao.activityLogForItem(1);

    expect(log.map((e) => e.note), ['Status: Sold', 'Item created']);
  });
}
