import 'package:drift/drift.dart';

class LocalActivityLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemLocalId => integer()();
  TextColumn get note => text()();
  TextColumn get createdAt => text()();
}
