import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/repositories/conflicts_repository.dart';
import 'package:stc_frontend_flutter/domain/sync_conflict.dart';

Future<int> _insertConflictedExpense(AppDatabase db) async {
  final localId = await db.expensesLocalDao.insertExpense(LocalExpensesCompanion.insert(
    databaseName: 'clearout',
    description: const Value('Mine'),
    serverId: const Value(5),
    syncStatus: const Value('conflicted'),
    version: const Value(3),
    createdAt: '2026-01-01 00:00:00',
    updatedAt: '2026-01-01 00:00:00',
  ));
  await db.syncOutboxDao.recordConflict(SyncConflictsCompanion.insert(
    resourceType: 'expense',
    localId: localId,
    localPayload: '{"description":"Mine","amount":5.0}',
    serverPayload: '{"description":"Theirs","amount":7.0}',
    serverVersion: 4,
    detectedAt: '2026-01-02 00:00:00',
  ));
  return localId;
}

void main() {
  late AppDatabase db;
  late ConflictsRepository repo;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    repo = ConflictsRepository(db: db, databaseName: 'clearout');
  });

  tearDown(() => db.close());

  Future<SyncConflictItem> readConflict() async {
    final rows = await db.syncOutboxDao.allConflicts('clearout');
    final row = rows.single;
    return SyncConflictItem(
      id: row.id,
      resourceType: row.resourceType,
      localId: row.localId,
      localPayload: {'description': 'Mine', 'amount': 5.0},
      serverPayload: {'description': 'Theirs', 'amount': 7.0},
      serverVersion: row.serverVersion,
      detectedAt: row.detectedAt,
    );
  }

  test('watchConflicts emits every recorded conflict', () async {
    await _insertConflictedExpense(db);

    final conflicts = await repo.watchConflicts().first;

    expect(conflicts.single.resourceType, 'expense');
    expect(conflicts.single.differingFields, {'description', 'amount'});
  });

  test('resolveKeepMine re-queues the local payload with the server version as the new base, clearing the conflict', () async {
    final localId = await _insertConflictedExpense(db);
    final conflict = await readConflict();

    await repo.resolveKeepMine(conflict);

    expect(await db.syncOutboxDao.allConflicts('clearout'), isEmpty);
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    expect(pending.single.baseVersion, 4);
    final row = await db.expensesLocalDao.getByLocalId(localId);
    expect(row!.syncStatus, 'pending');
    expect(row.version, 4);
  });

  test('resolveKeepTheirs overwrites the local row with the server payload and clears the conflict', () async {
    final localId = await _insertConflictedExpense(db);
    final conflict = await readConflict();

    await repo.resolveKeepTheirs(conflict);

    expect(await db.syncOutboxDao.allConflicts('clearout'), isEmpty);
    expect(await db.syncOutboxDao.pendingEntries('clearout'), isEmpty);
    final row = await db.expensesLocalDao.getByLocalId(localId);
    expect(row!.syncStatus, 'synced');
    expect(row.version, 4);
  });

  test('resolveFieldByField merges chosen fields onto the server payload and re-queues', () async {
    await _insertConflictedExpense(db);
    final conflict = await readConflict();

    await repo.resolveFieldByField(conflict, {'description': 'Mine'});

    expect(await db.syncOutboxDao.allConflicts('clearout'), isEmpty);
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    expect(pending.single.payload, contains('"description":"Mine"'));
    expect(pending.single.payload, contains('"amount":7.0'));
  });
}
