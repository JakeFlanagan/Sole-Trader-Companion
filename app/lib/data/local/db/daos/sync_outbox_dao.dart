import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_conflicts.dart';
import '../tables/sync_outbox_entries.dart';

part 'sync_outbox_dao.g.dart';

@DriftAccessor(tables: [SyncOutboxEntries, SyncConflicts])
class SyncOutboxDao extends DatabaseAccessor<AppDatabase> with _$SyncOutboxDaoMixin {
  SyncOutboxDao(super.attachedDatabase);

  Future<int> enqueue(SyncOutboxEntriesCompanion entry) => into(syncOutboxEntries).insert(entry);

  /// Pending entries for [databaseName] - plus any entry still tagged with
  /// the pre-migration default `''` (see sync_outbox_entries.dart), so a
  /// not-yet-drained entry queued before per-database scoping existed
  /// doesn't get silently stranded un-synced forever; it just doesn't get
  /// the new scoping until it's next re-enqueued (every enqueue call site
  /// stamps a real databaseName going forward).
  Future<List<SyncOutboxEntry>> pendingEntries(String databaseName) {
    return (select(syncOutboxEntries)
          ..where((t) => t.status.equals('pending') & (t.databaseName.equals(databaseName) | t.databaseName.equals('')))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<void> markSynced(int id) => (delete(syncOutboxEntries)..where((t) => t.id.equals(id))).go();

  Future<void> markConflicted(int id, String lastError) {
    return (update(syncOutboxEntries)..where((t) => t.id.equals(id))).write(
      SyncOutboxEntriesCompanion(status: const Value('conflicted'), lastError: Value(lastError)),
    );
  }

  Future<void> recordFailure(int id, String error) {
    return (update(syncOutboxEntries)..where((t) => t.id.equals(id))).write(
      SyncOutboxEntriesCompanion(lastError: Value(error)),
    );
  }

  Future<int> recordConflict(SyncConflictsCompanion conflict) => into(syncConflicts).insert(conflict);

  /// Same `databaseName` (plus legacy-`''`) scoping as [pendingEntries] -
  /// see that method's docstring.
  Future<List<SyncConflict>> allConflicts(String databaseName) {
    return (select(syncConflicts)
          ..where((t) => t.databaseName.equals(databaseName) | t.databaseName.equals(''))
          ..orderBy([(t) => OrderingTerm.desc(t.detectedAt)]))
        .get();
  }

  Stream<List<SyncConflict>> watchAllConflicts(String databaseName) {
    return (select(syncConflicts)
          ..where((t) => t.databaseName.equals(databaseName) | t.databaseName.equals(''))
          ..orderBy([(t) => OrderingTerm.desc(t.detectedAt)]))
        .watch();
  }

  Future<void> deleteConflict(int id) => (delete(syncConflicts)..where((t) => t.id.equals(id))).go();
}
