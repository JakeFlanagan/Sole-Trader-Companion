import 'package:drift/drift.dart';

/// A paused sync op whose base version didn't match the server's current
/// version - i.e. the row was edited elsewhere while this device was
/// offline. Storage only in this plan; a future Conflicts screen (see the
/// design spec) reads this table to let the user resolve each one.
class SyncConflicts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get resourceType => text()();
  IntColumn get localId => integer()();
  TextColumn get localPayload => text()();
  TextColumn get serverPayload => text()();
  IntColumn get serverVersion => integer()();
  TextColumn get detectedAt => text()();
  // Same column, same "empty matches every database" convention as
  // SyncOutboxEntries.databaseName - see that table's docstring.
  TextColumn get databaseName => text().withDefault(const Constant(''))();
}
