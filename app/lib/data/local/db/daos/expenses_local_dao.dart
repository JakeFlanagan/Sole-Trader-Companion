import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_expenses.dart';

part 'expenses_local_dao.g.dart';

@DriftAccessor(tables: [LocalExpenses])
class ExpensesLocalDao extends DatabaseAccessor<AppDatabase> with _$ExpensesLocalDaoMixin {
  ExpensesLocalDao(super.attachedDatabase);

  Future<int> insertExpense(LocalExpensesCompanion expense) => into(localExpenses).insert(expense);

  Future<bool> updateExpense(LocalExpensesCompanion expense) => update(localExpenses).replace(expense);

  Future<LocalExpense?> getByLocalId(int localId) {
    return (select(localExpenses)..where((t) => t.localId.equals(localId))).getSingleOrNull();
  }

  Future<LocalExpense?> getByServerId(int serverId) {
    return (select(localExpenses)..where((t) => t.serverId.equals(serverId))).getSingleOrNull();
  }

  Future<List<LocalExpense>> allForDatabase(String databaseName) {
    return (select(localExpenses)
          ..where((t) => t.databaseName.equals(databaseName) & t.deletedAt.equals(''))
          ..orderBy([(t) => OrderingTerm.desc(t.expenseDate)]))
        .get();
  }

  Stream<List<LocalExpense>> watchAllForDatabase(String databaseName) {
    return (select(localExpenses)
          ..where((t) => t.databaseName.equals(databaseName) & t.deletedAt.equals(''))
          ..orderBy([(t) => OrderingTerm.desc(t.expenseDate)]))
        .watch();
  }
}
