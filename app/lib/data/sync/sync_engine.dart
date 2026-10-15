// ignore_for_file: prefer_initializing_formals - SyncEngine's constructor
// keeps plain `db`/`databaseName` params (not `this._db` etc.) so its
// public signature stays underscore-free.
import 'package:drift/drift.dart';

import '../local/db/app_database.dart';
import '../remote/selected_database.dart';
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
    // Fetched from the same database the rows are merged into, even if the
    // tab switches database mid-request.
    final rows = await _pinned(_databaseName, fetch.fetchAll);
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
      switch (await _push(entry, handler)) {
        case _Outcome.synced:
          synced++;
        case _Outcome.conflicted:
          conflicted++;
        case _Outcome.failed:
          failed++;
      }
    }

    return SyncDrainSummary(synced: synced, conflicted: conflicted, failed: failed);
  }

  /// Pushes this engine's resource types from EVERY database, not just
  /// this engine's own. Used before logout so changes made in other
  /// databases get a chance to reach the server before the local copy is
  /// wiped. Safe because [_push] pins each request to the entry's own
  /// database. Entries of types this engine has no handler for are left
  /// alone for the engine that does.
  Future<SyncDrainSummary> drainAllDatabases() => _gate.track(() async {
        var synced = 0;
        var conflicted = 0;
        var failed = 0;
        for (final entry in await _db.syncOutboxDao.allPendingEntries()) {
          final handler = _handlers[entry.resourceType];
          if (handler == null) continue;
          switch (await _push(entry, handler)) {
            case _Outcome.synced:
              synced++;
            case _Outcome.conflicted:
              conflicted++;
            case _Outcome.failed:
              failed++;
          }
        }
        return SyncDrainSummary(synced: synced, conflicted: conflicted, failed: failed);
      });

  Future<_Outcome> _push(SyncOutboxEntry entry, SyncHandler handler) async {
    // Sent to the database the change was made in, not whichever one the
    // tab has open now. A legacy entry with no database recorded falls
    // back to this engine's database, and failing that, the tab's.
    final target = entry.databaseName.isNotEmpty ? entry.databaseName : _databaseName;
    final result = await _pinned(target, () => handler.push(entry));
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
        return _Outcome.synced;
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
        return _Outcome.conflicted;
      case SyncPushFailure(:final message):
        await _db.syncOutboxDao.recordFailure(entry.id, message);
        return _Outcome.failed;
    }
  }

  /// Runs [body] with its requests pinned to [databaseName]; with no name,
  /// requests fall back to the tab's selected database as before.
  Future<T> _pinned<T>(String databaseName, Future<T> Function() body) =>
      databaseName.isEmpty ? body() : runForDatabase(databaseName, body);
}

enum _Outcome { synced, conflicted, failed }
