import 'package:drift/drift.dart';

/// Mirrors stc-backend-flask's `templates` table (reusable listing-
/// description snippets - see API.md's Templates section).
class LocalTemplates extends Table {
  IntColumn get localId => integer().autoIncrement()();
  IntColumn get serverId => integer().nullable()();
  TextColumn get databaseName => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  TextColumn get category => text().withDefault(const Constant(''))();
  // Named `templateText`, not `text` - a column getter named `text` shadows
  // the inherited `text()` column-builder method used by every other column
  // declaration in this class, which drift_dev's analyzer can't parse.
  TextColumn get templateText => text().withDefault(const Constant(''))();
  TextColumn get deletedAt => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
}
