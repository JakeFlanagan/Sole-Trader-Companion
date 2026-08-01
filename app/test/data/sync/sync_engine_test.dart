import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/sync/sync_engine.dart';
import 'package:stc_frontend_flutter/data/sync/sync_handler.dart';

class FakeSyncHandler implements SyncHandler {
  final List<SyncOutboxEntry> pushedEntries = [];
  SyncPushResult Function(SyncOutboxEntry entry)? nextResult;

  @override
  Future<SyncPushResult> push(SyncOutboxEntry entry) async {
    pushedEntries.add(entry);
    return nextResult?.call(entry) ?? SyncPushSuccess(serverId: 999, newVersion: 2);
  }
}

class FakePullHandler implements PullHandler {
  List<Map<String, dynamic>> nextRows = const [];
  var callCount = 0;

  @override
  Future<List<Map<String, dynamic>>> fetchAll() async {
    callCount++;
    return nextRows;
  }
}

Future<int> enqueue(AppDatabase db, {required String opType, int localId = 1, int? baseVersion}) {
  return db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
    resourceType: 'item',
    localId: localId,
    opType: opType,
    payload: '{"name":"Test"}',
    baseVersion: Value(baseVersion),
    createdAt: '2026-01-01 00:00:00',
  ));
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  test('drainOutbox pushes every pending entry and clears synced ones', () async {
    await enqueue(db, opType: 'create');
    await enqueue(db, opType: 'create', localId: 2);
    final handler = FakeSyncHandler();
    final engine = SyncEngine(db: db)..registerHandler('item', handler);

    final summary = await engine.drainOutbox();

    expect(summary.synced, 2);
    expect(summary.conflicted, 0);
    expect(summary.failed, 0);
    expect(handler.pushedEntries.length, 2);
    expect(await db.syncOutboxDao.pendingEntries(''), isEmpty);
  });

  test('an unregistered resourceType is treated as a failure, not a crash', () async {
    await enqueue(db, opType: 'create');
    final engine = SyncEngine(db: db); // no handler registered

    final summary = await engine.drainOutbox();

    expect(summary.failed, 1);
    final pending = await db.syncOutboxDao.pendingEntries('');
    expect(pending.single.lastError, contains('no handler registered'));
  });

  test('a conflict marks the outbox entry conflicted and records it in SyncConflicts', () async {
    await enqueue(db, opType: 'update', baseVersion: 1);
    final handler = FakeSyncHandler()
      ..nextResult = (entry) => SyncPushConflict(currentVersion: 3, currentPayloadJson: '{"name":"Server Wins"}');
    final engine = SyncEngine(db: db)..registerHandler('item', handler);

    final summary = await engine.drainOutbox();

    expect(summary.conflicted, 1);
    expect(await db.syncOutboxDao.pendingEntries(''), isEmpty); // conflicted entries aren't "pending" anymore
    final conflicts = await db.select(db.syncConflicts).get();
    expect(conflicts.single.serverVersion, 3);
    expect(conflicts.single.serverPayload, '{"name":"Server Wins"}');
    expect(conflicts.single.localPayload, '{"name":"Test"}');
    // Verify the original outbox entry still exists with conflicted status (not deleted)
    final outboxEntries = await db.select(db.syncOutboxEntries).get();
    expect(outboxEntries.single.status, 'conflicted');
  });

  test('a network/server failure leaves the entry pending for the next drain, with lastError recorded', () async {
    await enqueue(db, opType: 'create');
    final handler = FakeSyncHandler()..nextResult = (entry) => SyncPushFailure('Network error');
    final engine = SyncEngine(db: db)..registerHandler('item', handler);

    final summary = await engine.drainOutbox();

    expect(summary.failed, 1);
    final pending = await db.syncOutboxDao.pendingEntries('');
    expect(pending.single.lastError, 'Network error');
  });

  test('a successful create calls the registered IdRemapHandler with the new server id', () async {
    await enqueue(db, opType: 'create', localId: 42);
    final handler = FakeSyncHandler()..nextResult = (entry) => SyncPushSuccess(serverId: 777, newVersion: 1);
    int? remappedOldId;
    int? remappedNewId;
    final engine = SyncEngine(db: db)
      ..registerHandler('item', handler)
      ..registerIdRemapHandler('item', (oldLocalId, newServerId) async {
        remappedOldId = oldLocalId;
        remappedNewId = newServerId;
      });

    await engine.drainOutbox();

    expect(remappedOldId, 42);
    expect(remappedNewId, 777);
  });

  test('a successful update does NOT call the IdRemapHandler (only create does)', () async {
    await enqueue(db, opType: 'update', localId: 1, baseVersion: 1);
    final handler = FakeSyncHandler();
    var remapCalled = false;
    final engine = SyncEngine(db: db)
      ..registerHandler('item', handler)
      ..registerIdRemapHandler('item', (_, _) async => remapCalled = true);

    await engine.drainOutbox();

    expect(remapCalled, isFalse);
  });

  test('entries are drained oldest-first', () async {
    await enqueue(db, opType: 'create', localId: 1);
    await enqueue(db, opType: 'create', localId: 2);
    await enqueue(db, opType: 'create', localId: 3);
    final handler = FakeSyncHandler();
    final engine = SyncEngine(db: db)..registerHandler('item', handler);

    await engine.drainOutbox();

    expect(handler.pushedEntries.map((e) => e.localId), [1, 2, 3]);
  });

  test('pull() fetches via the registered PullHandler and merges via the registered MergeHandler', () async {
    final fetch = FakePullHandler()..nextRows = [
      {'id': 1, 'name': 'From Server'},
    ];
    List<Map<String, dynamic>>? merged;
    final engine = SyncEngine(db: db)
      ..registerPullHandler('item', fetch, (rows) async {
        merged = rows;
      });

    await engine.pull('item');

    expect(fetch.callCount, 1);
    expect(merged, [{'id': 1, 'name': 'From Server'}]);
  });

  test('pull() for an unregistered resourceType is a no-op, not a crash', () async {
    final engine = SyncEngine(db: db);

    await engine.pull('nonexistent');
    // no assertion needed beyond "didn't throw" - there's nothing to
    // observe for a resource type nobody registered
  });
}
