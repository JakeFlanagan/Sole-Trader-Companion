import 'package:drift/drift.dart';

/// One queued local mutation awaiting push to the backend. Generic across
/// every resource type (items today, expenses/templates/settings later) -
/// the engine that drains this table (SyncEngine, see this plan's Task 4)
/// doesn't know what a "resourceType" string means, it just dispatches to
/// whichever SyncHandler is registered for it.
class SyncOutboxEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get resourceType => text()();
  IntColumn get localId => integer()();
  TextColumn get opType => text()();
  TextColumn get payload => text()();
  IntColumn get baseVersion => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get lastError => text().nullable()();
  TextColumn get createdAt => text()();
  // Which "database" (see local_items.dart etc.) this entry belongs to -
  // added so SyncOutboxDao.pendingEntries can drain only the currently
  // active database's own entries instead of every database an account
  // has, mirroring every other local table's scoping. Empty string is the
  // pre-migration default (existing rows from before this column existed)
  // and is deliberately treated as "matches every database" by every
  // query against this column, rather than backfilled by guesswork - see
  // pendingEntries' docstring.
  TextColumn get databaseName => text().withDefault(const Constant(''))();
}
