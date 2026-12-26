import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/items_api.dart';
import 'package:stc_frontend_flutter/data/sync/items_sync.dart';
import 'package:stc_frontend_flutter/data/sync/sync_engine.dart';
import 'package:stc_frontend_flutter/data/sync/sync_handler.dart';

class FakeItemsApi implements ItemsApi {
  final List<String> calls = [];
  List<Map<String, dynamic>> nextList = const [];
  Map<String, dynamic>? nextCreated;
  Map<String, dynamic>? nextUpdated;
  Object? nextError;
  // Task 4 addition: lets the ItemsRepository batchUpdate test configure a
  // meaningful return value, same reuse pattern as nextCreated/nextUpdated
  // above. Other consumers (batch actions, Task 7) will need this too.
  int nextBatchCount = 0;
  // Task 7 addition: records the args the batch-actions bulk update was
  // called with, so a test can assert the selected items' serverIds and the
  // update payload were sent correctly, not just that batchUpdate was
  // called. Default null is inert for every pre-Task-7 test that never
  // calls batchUpdate.
  List<int>? lastBatchIds;
  Map<String, dynamic>? lastBatchUpdates;
  // Task 5 addition: lets a test simulate the quick-advance "409
  // missing_fields, retry succeeds" flow without a mocking framework - set
  // nextError to a MissingFieldsException and failAdvanceOnce to true; the
  // first advance() call throws and then clears both nextError and this
  // flag, so a second call (the dialog's retry) falls through to
  // nextUpdated instead of throwing again. Backwards-compatible: existing
  // tests that only set nextError (never failAdvanceOnce) still throw on
  // every call, as before. advanceFieldsArgs records what `fields` each
  // call was made with, so a retry test can assert the filled-in values
  // were actually sent, not just that a second call happened.
  bool failAdvanceOnce = false;
  final List<Map<String, dynamic>> advanceFieldsArgs = [];

  @override
  Future<List<Map<String, dynamic>>> list() async {
    calls.add('list');
    return nextList;
  }

  @override
  Future<Map<String, dynamic>> get(int id) => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> fields) async {
    calls.add('create');
    if (nextError != null) throw nextError!;
    return nextCreated!;
  }

  @override
  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> fields, {required int version}) async {
    calls.add('update');
    if (nextError != null) throw nextError!;
    return nextUpdated!;
  }

  @override
  Future<void> delete(int id) async {
    calls.add('delete');
    if (nextError != null) throw nextError!;
  }

  @override
  Future<Map<String, dynamic>> advance(int id, {Map<String, dynamic> fields = const {}}) async {
    calls.add('advance');
    advanceFieldsArgs.add(fields);
    if (nextError != null) {
      final error = nextError!;
      if (failAdvanceOnce) {
        failAdvanceOnce = false;
        nextError = null;
      }
      throw error;
    }
    return nextUpdated!;
  }

  @override
  Future<int> batchUpdate(List<int> ids, Map<String, dynamic> updates) async {
    calls.add('batchUpdate');
    lastBatchIds = ids;
    lastBatchUpdates = updates;
    if (nextError != null) throw nextError!;
    return nextBatchCount;
  }

  @override
  Future<Map<String, dynamic>> setPaidDate(int id, String paidDate) async {
    calls.add('setPaidDate');
    if (nextError != null) throw nextError!;
    return nextUpdated!;
  }

  List<Map<String, dynamic>> nextLog = const [];
  List<Map<String, dynamic>> nextPrices = const [];
  List<Map<String, dynamic>> nextSales = const [];

  @override
  Future<List<Map<String, dynamic>>> getLog(int id) async {
    calls.add('getLog');
    return nextLog;
  }

  @override
  Future<void> postLog(int id, String note) async {
    calls.add('postLog');
  }

  @override
  Future<List<Map<String, dynamic>>> getPrices(int id) async {
    calls.add('getPrices');
    return nextPrices;
  }

  @override
  Future<List<Map<String, dynamic>>> getSales(int id) async {
    calls.add('getSales');
    return nextSales;
  }

  @override
  Future<Map<String, dynamic>> updateSaleReturnShippingCost(int itemId, int saleId, double returnShippingCost) async {
    calls.add('updateSaleReturnShippingCost');
    return {'id': saleId, 'return_shipping_cost': returnShippingCost};
  }

  @override
  Future<Map<String, dynamic>> relistPlatforms(int id) async {
    calls.add('relistPlatforms');
    if (nextError != null) throw nextError!;
    return nextUpdated!;
  }

  @override
  Future<Map<String, dynamic>> resetRelistedCount(int id) async {
    calls.add('resetRelistedCount');
    if (nextError != null) throw nextError!;
    return nextUpdated!;
  }

  Map<String, dynamic> nextImportResult = const {'created': 0, 'skipped': []};

  @override
  Future<Map<String, dynamic>> importCsv(String content) async {
    calls.add('importCsv');
    if (nextError != null) throw nextError!;
    return nextImportResult;
  }
}

Future<int> insertLocalItem(AppDatabase db, {String syncStatus = 'pending', int? serverId, String name = 'Test'}) {
  return db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
    databaseName: 'clearout',
    name: name,
    serverId: Value(serverId),
    syncStatus: Value(syncStatus),
    createdAt: '2026-01-01 00:00:00',
    updatedAt: '2026-01-01 00:00:00',
  ));
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  group('ItemsSyncHandler push - create', () {
    test('a create op calls ItemsApi.create and writes serverId/version/synced back into the row', () async {
      final localId = await insertLocalItem(db);
      final api = FakeItemsApi()..nextCreated = {'id': 501, 'name': 'Test', 'version': 1};
      final handler = ItemsSyncHandler(db: db, api: api);
      final entry = SyncOutboxEntry(
        id: 1, resourceType: 'item', localId: localId, opType: 'create',
        payload: '{"name":"Test"}', baseVersion: null, status: 'pending', lastError: null,
        createdAt: '2026-01-01 00:00:00',
        databaseName: '',
      );

      final result = await handler.push(entry);

      expect(result, isA<SyncPushSuccess>());
      expect(api.calls, ['create']);
      final row = await db.itemsLocalDao.getByLocalId(localId);
      expect(row!.serverId, 501);
      expect(row.version, 1);
      expect(row.syncStatus, 'synced');
    });

    test('a create op whose row already has a serverId skips re-creating (idempotency guard)', () async {
      final localId = await insertLocalItem(db, serverId: 999, syncStatus: 'synced');
      final api = FakeItemsApi();
      final handler = ItemsSyncHandler(db: db, api: api);
      final entry = SyncOutboxEntry(
        id: 1, resourceType: 'item', localId: localId, opType: 'create',
        payload: '{"name":"Test"}', baseVersion: null, status: 'pending', lastError: null,
        createdAt: '2026-01-01 00:00:00',
        databaseName: '',
      );

      final result = await handler.push(entry);

      expect(result, isA<SyncPushSuccess>());
      expect(api.calls, isEmpty); // no second POST /items
    });
  });

  group('ItemsSyncHandler push - update', () {
    test('an update op calls ItemsApi.update and writes the new version back', () async {
      final localId = await insertLocalItem(db, serverId: 5, syncStatus: 'pending');
      final api = FakeItemsApi()..nextUpdated = {'id': 5, 'name': 'Renamed', 'version': 4};
      final handler = ItemsSyncHandler(db: db, api: api);
      final entry = SyncOutboxEntry(
        id: 1, resourceType: 'item', localId: localId, opType: 'update',
        payload: '{"name":"Renamed"}', baseVersion: 3, status: 'pending', lastError: null,
        createdAt: '2026-01-01 00:00:00',
        databaseName: '',
      );

      final result = await handler.push(entry);

      expect(result, isA<SyncPushSuccess>());
      final row = await db.itemsLocalDao.getByLocalId(localId);
      expect(row!.version, 4);
      expect(row.syncStatus, 'synced');
    });

    test('a version conflict maps to SyncPushConflict and marks the row conflicted', () async {
      final localId = await insertLocalItem(db, serverId: 5, syncStatus: 'pending');
      final api = FakeItemsApi()
        ..nextError = const ItemVersionConflictException({'id': 5, 'name': 'Server Wins', 'version': 9});
      final handler = ItemsSyncHandler(db: db, api: api);
      final entry = SyncOutboxEntry(
        id: 1, resourceType: 'item', localId: localId, opType: 'update',
        payload: '{"name":"Mine"}', baseVersion: 3, status: 'pending', lastError: null,
        createdAt: '2026-01-01 00:00:00',
        databaseName: '',
      );

      final result = await handler.push(entry) as SyncPushConflict;

      expect(result.currentVersion, 9);
      final row = await db.itemsLocalDao.getByLocalId(localId);
      expect(row!.syncStatus, 'conflicted');
    });
  });

  group('ItemsSyncHandler push - delete', () {
    test('a delete op calls ItemsApi.delete', () async {
      final localId = await insertLocalItem(db, serverId: 5, syncStatus: 'pending');
      final api = FakeItemsApi();
      final handler = ItemsSyncHandler(db: db, api: api);
      final entry = SyncOutboxEntry(
        id: 1, resourceType: 'item', localId: localId, opType: 'delete',
        payload: '{}', baseVersion: null, status: 'pending', lastError: null,
        createdAt: '2026-01-01 00:00:00',
        databaseName: '',
      );

      final result = await handler.push(entry);

      expect(result, isA<SyncPushSuccess>());
      expect(api.calls, ['delete']);
    });
  });

  group('ItemsPullHandler + merge', () {
    test('fetchAll returns the raw list from ItemsApi.list', () async {
      final api = FakeItemsApi()..nextList = [{'id': 1, 'name': 'Remote'}];
      final pull = ItemsPullHandler(api);

      final rows = await pull.fetchAll();

      expect(rows.single['name'], 'Remote');
    });

    test('mergeItemsFromServer inserts a new remote item not seen locally before', () async {
      await mergeItemsFromServer(db, [
        {
          'id': 100, 'name': 'Brand New', 'version': 1,
          'created_at': '2026-01-01 00:00:00', 'updated_at': '2026-01-01 00:00:00',
        },
      ], 'clearout');

      final rows = await db.itemsLocalDao.allForDatabase('clearout');
      expect(rows.single.name, 'Brand New');
      expect(rows.single.serverId, 100);
      expect(rows.single.syncStatus, 'synced');
    });

    test('mergeItemsFromServer overwrites an existing synced row with no pending edits', () async {
      await insertLocalItem(db, serverId: 100, syncStatus: 'synced', name: 'Old Name');

      await mergeItemsFromServer(db, [
        {
          'id': 100, 'name': 'Updated On Server', 'version': 2,
          'created_at': '2026-01-01 00:00:00', 'updated_at': '2026-01-02 00:00:00',
        },
      ], 'clearout');

      final rows = await db.itemsLocalDao.allForDatabase('clearout');
      expect(rows.single.name, 'Updated On Server');
      expect(rows.single.version, 2);
    });

    test('mergeItemsFromServer leaves a row with pending local edits untouched', () async {
      final localId = await insertLocalItem(db, serverId: 100, syncStatus: 'pending', name: 'My Local Edit');

      await mergeItemsFromServer(db, [
        {
          'id': 100, 'name': 'Someone Else Changed It', 'version': 5,
          'created_at': '2026-01-01 00:00:00', 'updated_at': '2026-01-02 00:00:00',
        },
      ], 'clearout');

      final row = await db.itemsLocalDao.getByLocalId(localId);
      expect(row!.name, 'My Local Edit');
    });
  });

  group('registerItemsSync', () {
    test('wires push and pull into the engine under resourceType "item"', () async {
      final api = FakeItemsApi()..nextCreated = {'id': 1, 'name': 'X', 'version': 1};
      final engine = SyncEngine(db: db);
      registerItemsSync(engine, db, api, 'clearout');
      final localId = await insertLocalItem(db);
      await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
        resourceType: 'item', localId: localId, opType: 'create', payload: '{}',
        createdAt: '2026-01-01 00:00:00',
      ));

      final summary = await engine.drainOutbox();

      expect(summary.synced, 1);
      expect(api.calls, contains('create'));
    });
  });
}
