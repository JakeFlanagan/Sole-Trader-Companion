import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  test('inserting an item assigns a localId and it round-trips', () async {
    final localId = await db.itemsLocalDao.insertItem(
      LocalItemsCompanion.insert(
        databaseName: 'clearout',
        name: 'Test Widget',
        createdAt: '2026-01-01 00:00:00',
        updatedAt: '2026-01-01 00:00:00',
      ),
    );

    final row = await db.itemsLocalDao.getByLocalId(localId);

    expect(row, isNotNull);
    expect(row!.name, 'Test Widget');
    expect(row.databaseName, 'clearout');
    expect(row.primaryStatus, 'List');
    expect(row.subStatus, 'Draft');
    expect(row.version, 1);
    expect(row.syncStatus, 'synced');
    expect(row.serverId, isNull);
  });

  test('allForDatabase only returns rows for the given database, excludes soft-deleted', () async {
    await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout',
      name: 'In clearout',
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));
    await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'sole_trader',
      name: 'In sole_trader',
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));
    await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout',
      name: 'Deleted in clearout',
      deletedAt: const Value('2026-01-02 00:00:00'),
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));

    final rows = await db.itemsLocalDao.allForDatabase('clearout');

    expect(rows.map((r) => r.name), ['In clearout']);
  });

  test('updateItem replaces fields by localId and bumps version', () async {
    final localId = await db.itemsLocalDao.insertItem(
      LocalItemsCompanion.insert(
        databaseName: 'clearout',
        name: 'Original',
        createdAt: '2026-01-01 00:00:00',
        updatedAt: '2026-01-01 00:00:00',
      ),
    );
    final original = (await db.itemsLocalDao.getByLocalId(localId))!;

    await db.itemsLocalDao.updateItem(original.copyWith(
      name: 'Renamed',
      salePrice: 25,
      version: 2,
    ).toCompanion(true));

    final updated = await db.itemsLocalDao.getByLocalId(localId);
    expect(updated!.name, 'Renamed');
    expect(updated.salePrice, 25);
    expect(updated.version, 2);
  });

  test('watchAllForDatabase emits a new list when a row is inserted', () async {
    final stream = db.itemsLocalDao.watchAllForDatabase('clearout');
    final emissions = <int>[];
    final sub = stream.listen((rows) => emissions.add(rows.length));
    await Future<void>.delayed(Duration.zero);

    await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout',
      name: 'Watched Item',
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));
    await Future<void>.delayed(Duration.zero);

    expect(emissions, [0, 1]);
    await sub.cancel();
  });
}
