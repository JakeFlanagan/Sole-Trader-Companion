import 'package:drift/drift.dart';

class LocalSaleHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemLocalId => integer()();
  TextColumn get soldOn => text().withDefault(const Constant(''))();
  TextColumn get buyerName => text().withDefault(const Constant(''))();
  RealColumn get salePrice => real().withDefault(const Constant(0))();
  RealColumn get fees => real().withDefault(const Constant(0))();
  RealColumn get shippingCost => real().withDefault(const Constant(0))();
  TextColumn get shippingMethod => text().withDefault(const Constant(''))();
  TextColumn get trackingRef => text().withDefault(const Constant(''))();
  TextColumn get paidDate => text().withDefault(const Constant(''))();
  RealColumn get refundAmount => real().withDefault(const Constant(0))();
  BoolColumn get reimbursed => boolean().withDefault(const Constant(false))();
  RealColumn get reimbursedAmount => real().withDefault(const Constant(0))();
  RealColumn get returnShippingCost => real().withDefault(const Constant(0))();
  TextColumn get endedStatus => text().withDefault(const Constant(''))();
  TextColumn get endedAt => text()();
}
