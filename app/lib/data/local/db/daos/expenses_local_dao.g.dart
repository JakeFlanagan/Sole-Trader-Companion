// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expenses_local_dao.dart';

// ignore_for_file: type=lint
mixin _$ExpensesLocalDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalExpensesTable get localExpenses => attachedDatabase.localExpenses;
  ExpensesLocalDaoManager get managers => ExpensesLocalDaoManager(this);
}

class ExpensesLocalDaoManager {
  final _$ExpensesLocalDaoMixin _db;
  ExpensesLocalDaoManager(this._db);
  $$LocalExpensesTableTableManager get localExpenses =>
      $$LocalExpensesTableTableManager(_db.attachedDatabase, _db.localExpenses);
}
