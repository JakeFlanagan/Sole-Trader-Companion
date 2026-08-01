// ignore_for_file: prefer_initializing_formals - SyncEngine's constructor
// keeps plain `db`/`databaseName` params (not `this._db` etc.) so its
// public signature stays underscore-free.
import 'package:drift/drift.dart';

import '../local/db/app_database.dart';
import 'sync_gate.dart';
import 'sync_handler.dart';

class SyncDrainSummary {
  const SyncDrainSummary({required this.synced, required this.conflicted, required this.failed});
  final int synced;
  final int conflicted;
  final int failed;
}

class SyncEngine {
  // databaseName/syncGate default rather than being required: most tests
  // construct a SyncEngine with just `db` and never touch either concern
  // (an unscoped '' databaseName still matches every pre-existing test
  // row, since '' is the same "matches every database" value every
  // pre-migration/never-tagged outbox row already has - see
  // sync_outbox_entries.dart; a private throwaway SyncGate no one calls
  // waitForIdle on is simply inert).
  SyncEngine({required AppDatabase db, String databaseName = '', SyncGate? syncGate})
      : _db = db,
        _databaseName = databaseName,
        _gate = syncGate ?? SyncGate();

  final AppDatabase _db;
  final String _databaseName;
  final SyncGate _gate;
  final Map<String, SyncHandler> _handlers = {};
  final Map<String, IdRemapHandler> _idRemapHandlers = {};
  final Map<String, (PullHandler, MergeHandler)> _pullHandlers = {};

  void registerHandler(String resourceType, SyncHandler handler) {
    _handlers[resourceType] = handler;
  }

  void registerIdRemapHandler(String resourceType, IdRemapHandler handler) {
    _idRemapHandlers[resourceType] = handler;
  }

  void registerPullHandler(String resourceType, PullHandler fetch, MergeHandler merge) {
    _pullHandlers[resourceType] = (fetch, merge);
  }

  Future<void> pull(String resourceType) => _gate.track(() => _pull(resourceType));

  Future<void> _pull(String resourceType) async {
    final registered = _pullHandlers[resourceType];
    if (registered == null) return;
    final (fetch, merge) = registered;
    final rows = await fetch.fetchAll();
    await merge(rows);
  }

  Future<SyncDrainSummary> drainOutbox() => _gate.track(_drainOutbox);

  Future<SyncDrainSummary> _drainOutbox() async {
    var synced = 0;
    var conflicted = 0;
    var failed = 0;

    final entries = await _db.syncOutboxDao.pendingEntries(_databaseName);
    for (final entry in entries) {
      final handler = _handlers[entry.resourceType];
      if (handler == null) {
        await _db.syncOutboxDao.recordFailure(entry.id, 'no handler registered for ${entry.resourceType}');
        failed++;
        continue;
      }

      final result = await handler.push(entry);
      switch (result) {
        case SyncPushSuccess(:final serverId):
          // The new version (SyncPushSuccess.newVersion) is available to the
          // caller's SyncHandler implementation via the same push() call -
          // the engine itself doesn't write it anywhere, since it doesn't
          // know the shape of the resource table it belongs to (that's the
          // owning feature's job, done inside its SyncHandler.push() before
          // returning).
          await _db.syncOutboxDao.markSynced(entry.id);
          if (entry.opType == 'create') {
            final remap = _idRemapHandlers[entry.resourceType];
            if (remap != null) {
              await remap(entry.localId, serverId);
            }
          }
          synced++;
        case SyncPushConflict(:final currentVersion, :final currentPayloadJson):
          await _db.syncOutboxDao.recordConflict(SyncConflictsCompanion.insert(
            resourceType: entry.resourceType,
            localId: entry.localId,
            localPayload: entry.payload,
            serverPayload: currentPayloadJson,
            serverVersion: currentVersion,
            detectedAt: DateTime.now().toIso8601String(),
            // Carried over from the outbox entry that produced this
            // conflict, not from _databaseName - so a legacy ('')
            // pre-migration entry still produces a conflict every
            // database can see, matching pendingEntries' own convention.
            databaseName: Value(entry.databaseName),
          ));
          await _db.syncOutboxDao.markConflicted(entry.id, 'version_conflict');
          conflicted++;
        case SyncPushFailure(:final message):
          await _db.syncOutboxDao.recordFailure(entry.id, message);
          failed++;
      }
    }

    return SyncDrainSummary(synced: synced, conflicted: conflicted, failed: failed);
  }
}
