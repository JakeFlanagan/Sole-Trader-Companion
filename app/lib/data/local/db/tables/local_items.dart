import 'package:drift/drift.dart';

/// Mirrors stc-backend-flask's `items` table (db.py's SCHEMA) column for
/// column, plus local-only bookkeeping: `localId` (this device's own
/// autoincrement PK, independent of the server's `id`), `serverId`
/// (null until this row has been created on the backend), `databaseName`
/// (which of the user's backend "databases" this row belongs to - see
/// this file's plan task for why that's a column here, not a separate
/// local database file), `version` (mirrors the backend's optimistic-
/// concurrency counter), and `syncStatus` ('synced' | 'pending' |
/// 'conflicted' - what the outbox/engine has going on with this row).
class LocalItems extends Table {
  IntColumn get localId => integer().autoIncrement()();
  IntColumn get serverId => integer().nullable()();
  TextColumn get databaseName => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  TextColumn get name => text()();
  TextColumn get primaryStatus => text().withDefault(const Constant('List'))();
  TextColumn get subStatus => text().withDefault(const Constant('Draft'))();
  TextColumn get listedOn => text().withDefault(const Constant('[]'))();
  TextColumn get soldOn => text().withDefault(const Constant(''))();
  TextColumn get buyerName => text().withDefault(const Constant(''))();
  RealColumn get costPrice => real().withDefault(const Constant(0))();
  RealColumn get salePrice => real().withDefault(const Constant(0))();
  RealColumn get fees => real().withDefault(const Constant(0))();
  RealColumn get shippingCost => real().withDefault(const Constant(0))();
  TextColumn get shippingMethod => text().withDefault(const Constant(''))();
  BoolColumn get packed => boolean().withDefault(const Constant(false))();
  BoolColumn get hasPhotos => boolean().withDefault(const Constant(false))();
  TextColumn get trackingRef => text().withDefault(const Constant(''))();
  TextColumn get returnTrackingRef => text().withDefault(const Constant(''))();
  TextColumn get returnShippingMethod => text().withDefault(const Constant(''))();
  RealColumn get returnShippingCost => real().withDefault(const Constant(0))();
  TextColumn get source => text().withDefault(const Constant(''))();
  TextColumn get statusDate => text().withDefault(const Constant(''))();
  TextColumn get paidDate => text().withDefault(const Constant(''))();
  TextColumn get pendingPaymentDate => text().withDefault(const Constant(''))();
  TextColumn get reducedAt => text().withDefault(const Constant(''))();
  BoolColumn get reimbursed => boolean().withDefault(const Constant(false))();
  RealColumn get reimbursedAmount => real().withDefault(const Constant(0))();
  RealColumn get refundAmount => real().withDefault(const Constant(0))();
  TextColumn get listingTitle => text().withDefault(const Constant(''))();
  TextColumn get listingDescription => text().withDefault(const Constant(''))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get relistedCount => integer().withDefault(const Constant(0))();
  TextColumn get deletedAt => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}
