import 'package:drift/drift.dart';

/// One row per backend "database" - the whole `/settings` key/value blob
/// stored as a single JSON-encoded column (`raw`), since its keys are
/// open-ended and server-defaulted (see API.md's Settings section) rather
/// than a fixed set this table needs to model column-by-column.
class LocalSettings extends Table {
  TextColumn get databaseName => text()();
  TextColumn get raw => text().withDefault(const Constant('{}'))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();
  TextColumn get updatedAt => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {databaseName};
}
