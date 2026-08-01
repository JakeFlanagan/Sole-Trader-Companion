import 'package:drift/drift.dart';

import '../../../domain/expense.dart';
import '../db/app_database.dart';

Expense expenseFromLocalRow(LocalExpense row) {
  return Expense(
    localId: row.localId,
    serverId: row.serverId,
    databaseName: row.databaseName,
    version: row.version,
    syncStatus: row.syncStatus,
    description: row.description,
    category: row.category,
    amount: row.amount,
    expenseDate: row.expenseDate,
    notes: row.notes,
    deletedAt: row.deletedAt,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

LocalExpensesCompanion expenseToLocalCompanion(Expense expense) {
  return LocalExpensesCompanion(
    localId: Value(expense.localId),
    serverId: Value(expense.serverId),
    databaseName: Value(expense.databaseName),
    version: Value(expense.version),
    syncStatus: Value(expense.syncStatus),
    description: Value(expense.description),
    category: Value(expense.category),
    amount: Value(expense.amount),
    expenseDate: Value(expense.expenseDate),
    notes: Value(expense.notes),
    deletedAt: Value(expense.deletedAt),
    createdAt: Value(expense.createdAt),
    updatedAt: Value(expense.updatedAt),
  );
}

LocalExpensesCompanion expenseServerJsonToLocalCompanion(
  Map<String, dynamic> json, {
  required String databaseName,
  int? localId,
}) {
  final now = DateTime.now().toIso8601String();
  return LocalExpensesCompanion(
    localId: localId == null ? const Value.absent() : Value(localId),
    serverId: Value(json['id'] as int),
    databaseName: Value(databaseName),
    version: Value((json['version'] as num?)?.toInt() ?? 1),
    syncStatus: const Value('synced'),
    description: Value(json['description'] as String? ?? ''),
    category: Value(json['category'] as String? ?? ''),
    amount: Value((json['amount'] as num?)?.toDouble() ?? 0),
    expenseDate: Value(json['expense_date'] as String? ?? ''),
    notes: Value(json['notes'] as String? ?? ''),
    deletedAt: const Value(''),
    createdAt: Value(json['created_at'] as String? ?? now),
    updatedAt: Value(json['updated_at'] as String? ?? now),
  );
}

Map<String, dynamic> expenseToServerFields(Expense expense) {
  return {
    'description': expense.description,
    'category': expense.category,
    'amount': expense.amount,
    'expense_date': expense.expenseDate,
    'notes': expense.notes,
  };
}
