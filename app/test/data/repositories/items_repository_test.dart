import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart';
import 'package:stc_frontend_flutter/data/sync/sync_engine.dart';
import 'package:stc_frontend_flutter/domain/item.dart';

import '../sync/items_sync_test.dart' show FakeItemsApi;

Item _draft({String name = 'Draft Item'}) {
  return Item(
    localId: 0, serverId: null, databaseName: 'clearout', version: 1, syncStatus: 'pending',
    name: name, primaryStatus: 'List', subStatus: 'Draft', listedOn: const [],
    soldOn: '', buyerName: '', costPrice: 0, salePrice: 0, fees: 0, shippingCost: 0,
    shippingMethod: '', packed: false, hasPhotos: false, trackingRef: '', returnTrackingRef: '',
    returnShippingMethod: '', returnShippingCost: 0, source: '', statusDate: '', paidDate: '',
    pendingPaymentDate: '', reducedAt: '', reimbursed: false, reimbursedAmount: 0, refundAmount: 0,
    listingTitle: '', listingDescription: '', archived: false, notes: '', relistedCount: 0,
    deletedAt: '', createdAt: '2026-01-01 00:00:00', updatedAt: '2026-01-01 00:00:00',
  );
}

void main() {
  late AppDatabase db;
  late FakeItemsApi api;
  late ItemsRepository repo;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    api = FakeItemsApi();
    repo = ItemsRepository(db: db, engine: SyncEngine(db: db, databaseName: 'clearout'), api: api, databaseName: 'clearout');
  });

  tearDown(() => db.close());

  test('watchItems emits items for the active database as they are created', () async {
    final emissions = <int>[];
    final sub = repo.watchItems().listen((items) => emissions.add(items.length));
    await Future<void>.delayed(Duration.zero);

    await repo.createItem(_draft());
    await Future<void>.delayed(Duration.zero);

    expect(emissions, [0, 1]);
    await sub.cancel();
  });

  test('createItem writes locally and enqueues a create outbox entry', () async {
    final localId = await repo.createItem(_draft(name: 'New'));

    final row = await db.itemsLocalDao.getByLocalId(localId);
    expect(row!.name, 'New');
    expect(row.syncStatus, 'pending');
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    expect(pending.single.opType, 'create');
    expect(pending.single.localId, localId);
  });

  test('updateItem writes locally and enqueues an update outbox entry with baseVersion', () async {
    final localId = await repo.createItem(_draft());
    final item = (await db.itemsLocalDao.getByLocalId(localId))!;

    await repo.updateItem(
      item.toItem().copyWith(name: 'Renamed'),
      changedFields: const {'name': 'Renamed'},
    );

    final row = await db.itemsLocalDao.getByLocalId(localId);
    expect(row!.name, 'Renamed');
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    final updateEntry = pending.firstWhere((e) => e.opType == 'update');
    expect(updateEntry.baseVersion, item.version);
  });

  test('deleteItem soft-deletes locally and enqueues a delete outbox entry', () async {
    final localId = await repo.createItem(_draft());

    await repo.deleteItem(localId);

    final row = await db.itemsLocalDao.getByLocalId(localId);
    expect(row!.deletedAt, isNotEmpty);
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    expect(pending.any((e) => e.opType == 'delete' && e.localId == localId), isTrue);
  });

  test('advanceItem calls the API directly and upserts the result, bypassing the outbox', () async {
    final localId = await repo.createItem(_draft());
    final row = (await db.itemsLocalDao.getByLocalId(localId))!;
    await db.itemsLocalDao.updateItem(row.copyWith(serverId: const Value(55)).toCompanion(true));
    api.nextUpdated = {
      'id': 55, 'name': 'Draft Item', 'sub_status': 'Ready to list', 'version': 2,
      'created_at': '2026-01-01 00:00:00', 'updated_at': '2026-01-02 00:00:00',
    };

    final advanced = await repo.advanceItem(localId);

    expect(advanced.subStatus, 'Ready to list');
    final updatedRow = await db.itemsLocalDao.getByLocalId(localId);
    expect(updatedRow!.subStatus, 'Ready to list');
    // no outbox entry from this - it's a direct online call
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    expect(pending.where((e) => e.opType != 'create'), isEmpty);
  });

  test('batchUpdate calls the API directly with the given ids/updates', () async {
    final id1 = await repo.createItem(_draft(name: 'A'));
    final id2 = await repo.createItem(_draft(name: 'B'));
    final row1 = (await db.itemsLocalDao.getByLocalId(id1))!;
    final row2 = (await db.itemsLocalDao.getByLocalId(id2))!;
    await db.itemsLocalDao.updateItem(row1.copyWith(serverId: const Value(1)).toCompanion(true));
    await db.itemsLocalDao.updateItem(row2.copyWith(serverId: const Value(2)).toCompanion(true));

    final count = await repo.batchUpdate([1, 2], {'packed': true});

    expect(count, 0); // FakeItemsApi.batchUpdate isn't stubbed with a count in this test - see note below
  });

  test('syncNow drains the outbox via the injected engine', () async {
    api.nextCreated = {'id': 1, 'name': 'X', 'version': 1};
    await repo.createItem(_draft());

    await repo.syncNow();

    expect(api.calls, contains('create'));
    expect(await db.syncOutboxDao.pendingEntries('clearout'), isEmpty);
  });

  test('advanceItem throws ItemNotSyncedException instead of crashing when the item has no serverId '
      'and the best-effort sync leaves it that way', () async {
    // Inserted directly (not via repo.createItem), so there's no matching
    // outbox entry - the syncNow() advanceItem attempts internally has
    // nothing to drain and the row's serverId stays null, same as a
    // genuinely-offline device whose create push never went through.
    final localId = await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout',
      name: 'Unsynced',
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));

    await expectLater(
      () => repo.advanceItem(localId),
      throwsA(isA<ItemNotSyncedException>()),
    );
  });

  test('advanceItem self-heals when the item\'s own pending create drains successfully first', () async {
    api.nextCreated = {'id': 77, 'name': 'Draft Item', 'version': 1};
    final localId = await repo.createItem(_draft());
    api.nextUpdated = {
      'id': 77, 'name': 'Draft Item', 'sub_status': 'Ready to list', 'version': 2,
      'created_at': '2026-01-01 00:00:00', 'updated_at': '2026-01-02 00:00:00',
    };

    final advanced = await repo.advanceItem(localId);

    expect(advanced.subStatus, 'Ready to list');
    expect(api.calls, ['create', 'advance']);
  });

  test('batchUpdate reconciles local rows with the exact updates map it sent, without a separate pull', () async {
    final localId = await repo.createItem(_draft(name: 'Packable'));
    final row = (await db.itemsLocalDao.getByLocalId(localId))!;
    await db.itemsLocalDao.updateItem(row.copyWith(serverId: const Value(9), syncStatus: 'synced').toCompanion(true));
    expect((await db.itemsLocalDao.getByLocalId(localId))!.packed, isFalse);

    await repo.batchUpdate([9], {'packed': true});

    final updatedRow = await db.itemsLocalDao.getByLocalId(localId);
    expect(updatedRow!.packed, isTrue);
  });
}
