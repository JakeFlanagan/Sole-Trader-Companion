import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/expenses_api.dart';
import 'package:stc_frontend_flutter/data/sync/expenses_sync.dart';
import 'package:stc_frontend_flutter/data/sync/sync_engine.dart';
import 'package:stc_frontend_flutter/data/sync/sync_handler.dart';

class FakeExpensesApi implements ExpensesApi {
  final List<String> calls = [];
  List<Map<String, dynamic>> nextList = const [];
  Map<String, dynamic>? nextCreated;
  Map<String, dynamic>? nextUpdated;
  Object? nextError;

  @override
  Future<List<Map<String, dynamic>>> list() async {
    calls.add('list');
    return nextList;
  }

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
}

Future<int> insertLocalExpense(AppDatabase db, {String syncStatus = 'pending', int? serverId, String description = 'Tape'}) {
  return db.expensesLocalDao.insertExpense(LocalExpensesCompanion.insert(
    databaseName: 'clearout',
    description: Value(description),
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

  test('a create op calls ExpensesApi.create and writes serverId/version/synced back', () async {
    final localId = await insertLocalExpense(db);
    final api = FakeExpensesApi()..nextCreated = {'id': 501, 'description': 'Tape', 'version': 1};
    final handler = ExpensesSyncHandler(db: db, api: api);
    final entry = SyncOutboxEntry(
      id: 1, resourceType: 'expense', localId: localId, opType: 'create',
      payload: '{"description":"Tape"}', baseVersion: null, status: 'pending', lastError: null,
      createdAt: '2026-01-01 00:00:00',
      databaseName: '',
    );

    final result = await handler.push(entry);

    expect(result, isA<SyncPushSuccess>());
    final row = await db.expensesLocalDao.getByLocalId(localId);
    expect(row!.serverId, 501);
    expect(row.syncStatus, 'synced');
  });

  test('a version conflict maps to SyncPushConflict and marks the row conflicted', () async {
    final localId = await insertLocalExpense(db, serverId: 5, syncStatus: 'pending');
    final api = FakeExpensesApi()
      ..nextError = const VersionConflictException({'id': 5, 'description': 'Server Wins', 'version': 9});
    final handler = ExpensesSyncHandler(db: db, api: api);
    final entry = SyncOutboxEntry(
      id: 1, resourceType: 'expense', localId: localId, opType: 'update',
      payload: '{"description":"Mine"}', baseVersion: 3, status: 'pending', lastError: null,
      createdAt: '2026-01-01 00:00:00',
      databaseName: '',
    );

    final result = await handler.push(entry) as SyncPushConflict;

    expect(result.currentVersion, 9);
    final row = await db.expensesLocalDao.getByLocalId(localId);
    expect(row!.syncStatus, 'conflicted');
  });

  test('mergeExpensesFromServer inserts a new remote expense not seen locally', () async {
    await mergeExpensesFromServer(db, [
      {
        'id': 100, 'description': 'Brand New', 'version': 1,
        'created_at': '2026-01-01 00:00:00', 'updated_at': '2026-01-01 00:00:00',
      },
    ], 'clearout');

    final rows = await db.expensesLocalDao.allForDatabase('clearout');
    expect(rows.single.description, 'Brand New');
    expect(rows.single.serverId, 100);
  });

  test('mergeExpensesFromServer leaves a row with pending local edits untouched', () async {
    final localId = await insertLocalExpense(db, serverId: 100, syncStatus: 'pending', description: 'My Local Edit');

    await mergeExpensesFromServer(db, [
      {
        'id': 100, 'description': 'Someone Else Changed It', 'version': 5,
        'created_at': '2026-01-01 00:00:00', 'updated_at': '2026-01-02 00:00:00',
      },
    ], 'clearout');

    final row = await db.expensesLocalDao.getByLocalId(localId);
    expect(row!.description, 'My Local Edit');
  });

  test('registerExpensesSync wires push and pull into the engine under resourceType "expense"', () async {
    final api = FakeExpensesApi()..nextCreated = {'id': 1, 'description': 'X', 'version': 1};
    final engine = SyncEngine(db: db);
    registerExpensesSync(engine, db, api, 'clearout');
    final localId = await insertLocalExpense(db);
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'expense', localId: localId, opType: 'create', payload: '{}',
      createdAt: '2026-01-01 00:00:00',
    ));

    final summary = await engine.drainOutbox();

    expect(summary.synced, 1);
    expect(api.calls, contains('create'));
  });
}
