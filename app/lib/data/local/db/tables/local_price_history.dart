import 'package:drift/drift.dart';

class LocalPriceHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemLocalId => integer()();
  RealColumn get price => real()();
  TextColumn get recordedAt => text()();
}
