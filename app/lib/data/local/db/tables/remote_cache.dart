import 'package:drift/drift.dart';

/// Last-fetched-snapshot cache for read-only, server-computed reports
/// (Dashboard's `/stats`, Tax's `/tax`, Platforms' `/platforms`) - these
/// have no local recomputation while offline (see the design spec's "Out of
/// scope"), so the offline UX is just "show the last successful fetch with
/// a staleness banner", one row per (`databaseName`, `cacheKey`).
class RemoteCache extends Table {
  TextColumn get databaseName => text()();
  TextColumn get cacheKey => text()();
  TextColumn get payload => text()();
  TextColumn get fetchedAt => text()();

  @override
  Set<Column> get primaryKey => {databaseName, cacheKey};
}
