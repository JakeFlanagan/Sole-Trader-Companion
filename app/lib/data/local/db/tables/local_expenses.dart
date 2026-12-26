import 'package:drift/drift.dart';

/// Mirrors stc-backend-flask's `expenses` table - same local-bookkeeping
/// convention as [LocalItems] (`localId`/`serverId`/`databaseName`/
/// `version`/`syncStatus`).
class LocalExpenses extends Table {
  IntColumn get localId => integer().autoIncrement()();
  IntColumn get serverId => integer().nullable()();
  TextColumn get databaseName => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant(''))();
  RealColumn get amount => real().withDefault(const Constant(0))();
  TextColumn get expenseDate => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get deletedAt => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}
