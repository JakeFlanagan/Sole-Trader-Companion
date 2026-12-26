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

  test('enqueue then pendingEntries returns it, oldest first', () async {
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: 1,
      opType: 'create',
      payload: '{"name":"First"}',
      createdAt: '2026-01-01 00:00:00',
    ));
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: 2,
      opType: 'create',
      payload: '{"name":"Second"}',
      createdAt: '2026-01-02 00:00:00',
    ));

    final pending = await db.syncOutboxDao.pendingEntries('');

    expect(pending.map((e) => e.localId), [1, 2]);
    expect(pending.every((e) => e.status == 'pending'), isTrue);
  });

  test('markSynced removes the entry', () async {
    final id = await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: 1,
      opType: 'create',
      payload: '{}',
      createdAt: '2026-01-01 00:00:00',
    ));

    await db.syncOutboxDao.markSynced(id);

    expect(await db.syncOutboxDao.pendingEntries(''), isEmpty);
    expect(await db.select(db.syncOutboxEntries).get(), isEmpty);
  });

  test('markConflicted sets status and lastError, excludes it from pendingEntries', () async {
    final id = await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: 1,
      opType: 'update',
      payload: '{}',
      baseVersion: const Value(1),
      createdAt: '2026-01-01 00:00:00',
    ));

    await db.syncOutboxDao.markConflicted(id, 'version_conflict');

    expect(await db.syncOutboxDao.pendingEntries(''), isEmpty);
    // Verify the row still exists with correct status and error (not deleted)
    final all = await db.select(db.syncOutboxEntries).get();
    expect(all.single.status, 'conflicted');
    expect(all.single.lastError, 'version_conflict');
  });

  test('recordFailure keeps the entry pending but records the error for visibility', () async {
    final id = await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: 1,
      opType: 'create',
      payload: '{}',
      createdAt: '2026-01-01 00:00:00',
    ));

    await db.syncOutboxDao.recordFailure(id, 'Network error');

    final pending = await db.syncOutboxDao.pendingEntries('');
    expect(pending.single.lastError, 'Network error');
    expect(pending.single.status, 'pending');
  });

  test('recordConflict stores a resolvable conflict record', () async {
    await db.syncOutboxDao.recordConflict(SyncConflictsCompanion.insert(
      resourceType: 'item',
      localId: 1,
      localPayload: '{"name":"Mine"}',
      serverPayload: '{"name":"Theirs"}',
      serverVersion: 3,
      detectedAt: '2026-01-01 00:00:00',
    ));

    final conflicts = await db.select(db.syncConflicts).get();
    expect(conflicts.single.localPayload, '{"name":"Mine"}');
    expect(conflicts.single.serverVersion, 3);
  });

  group('databaseName scoping', () {
    test('pendingEntries only returns entries for the requested database', () async {
      await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
        resourceType: 'item',
        localId: 1,
        opType: 'create',
        payload: '{}',
        createdAt: '2026-01-01 00:00:00',
        databaseName: const Value('clearout'),
      ));
      await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
        resourceType: 'item',
        localId: 2,
        opType: 'create',
        payload: '{}',
        createdAt: '2026-01-01 00:00:00',
        databaseName: const Value('sole_trader'),
      ));

      expect((await db.syncOutboxDao.pendingEntries('clearout')).map((e) => e.localId), [1]);
      expect((await db.syncOutboxDao.pendingEntries('sole_trader')).map((e) => e.localId), [2]);
    });

    // A pre-migration entry (databaseName still the column's default '',
    // see sync_outbox_entries.dart) must keep draining no matter which
    // database is active - otherwise upgrading would silently strand any
    // not-yet-synced edit queued before this scoping existed.
    test('a legacy (empty databaseName) entry drains regardless of which database is active', () async {
      await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
        resourceType: 'item',
        localId: 1,
        opType: 'create',
        payload: '{}',
        createdAt: '2026-01-01 00:00:00',
      ));

      expect((await db.syncOutboxDao.pendingEntries('clearout')).map((e) => e.localId), [1]);
      expect((await db.syncOutboxDao.pendingEntries('sole_trader')).map((e) => e.localId), [1]);
    });

    test('allConflicts is scoped the same way', () async {
      await db.syncOutboxDao.recordConflict(SyncConflictsCompanion.insert(
        resourceType: 'item',
        localId: 1,
        localPayload: '{}',
        serverPayload: '{}',
        serverVersion: 2,
        detectedAt: '2026-01-01 00:00:00',
        databaseName: const Value('clearout'),
      ));

      expect(await db.syncOutboxDao.allConflicts('clearout'), hasLength(1));
      expect(await db.syncOutboxDao.allConflicts('sole_trader'), isEmpty);
    });
  });
}
