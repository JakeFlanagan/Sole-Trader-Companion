import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/expense.dart';
import '../local/db/app_database.dart';
import '../local/mappers/expense_mappers.dart';
import '../remote/api_client.dart';
import '../remote/expenses_api.dart';
import '../sync/expenses_sync.dart';
import '../sync/sync_engine.dart';
import '../sync/sync_gate.dart';
import 'databases_repository.dart';
import 'items_repository.dart' show appDatabaseProvider;

extension LocalExpenseToDomain on LocalExpense {
  Expense toExpense() => expenseFromLocalRow(this);
}

class ExpensesRepository {
  ExpensesRepository({
    required this.db,
    required this.engine,
    required this.api,
    required this.databaseName,
  }) {
    registerExpensesSync(engine, db, api, databaseName);
  }

  final AppDatabase db;
  final SyncEngine engine;
  final ExpensesApi api;
  final String databaseName;

  Stream<List<Expense>> watchExpenses() {
    return db.expensesLocalDao
        .watchAllForDatabase(databaseName)
        .map((rows) => rows.map((r) => r.toExpense()).toList());
  }

  Future<int> createExpense(Expense draft) async {
    final now = DateTime.now().toIso8601String();
    final localId = await db.expensesLocalDao.insertExpense(LocalExpensesCompanion.insert(
      databaseName: databaseName,
      description: Value(draft.description),
      category: Value(draft.category),
      amount: Value(draft.amount),
      expenseDate: Value(draft.expenseDate),
      notes: Value(draft.notes),
      syncStatus: const Value('pending'),
      createdAt: now,
      updatedAt: now,
    ));
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'expense',
      localId: localId,
      opType: 'create',
      payload: jsonEncode(expenseToServerFields(draft)),
      createdAt: now,
      databaseName: Value(databaseName),
    ));
    return localId;
  }

  Future<void> updateExpense(Expense expense) async {
    final current = (await db.expensesLocalDao.getByLocalId(expense.localId))!;
    await db.expensesLocalDao.updateExpense(
      expenseToLocalCompanion(expense).copyWith(syncStatus: const Value('pending')),
    );
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'expense',
      localId: expense.localId,
      opType: 'update',
      payload: jsonEncode(expenseToServerFields(expense)),
      baseVersion: Value(current.version),
      createdAt: DateTime.now().toIso8601String(),
      databaseName: Value(databaseName),
    ));
  }

  Future<void> deleteExpense(int localId) async {
    final row = (await db.expensesLocalDao.getByLocalId(localId))!;
    final now = DateTime.now().toIso8601String();
    await db.expensesLocalDao.updateExpense(row.copyWith(deletedAt: now, syncStatus: 'pending').toCompanion(true));
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'expense',
      localId: localId,
      opType: 'delete',
      payload: '{}',
      createdAt: now,
      databaseName: Value(databaseName),
    ));
  }

  Future<void> syncNow() => engine.drainOutbox();

  Future<void> pullFromServer() => engine.pull('expense');
}

final expensesApiProvider = Provider<ExpensesApi>((ref) => DioExpensesApi(ref.watch(apiClientProvider)));

final expensesRepositoryProvider = Provider<ExpensesRepository>((ref) {
  final activeDatabase = ref.watch(databasesRepositoryProvider).value?.active ?? '';
  return ExpensesRepository(
    db: ref.read(appDatabaseProvider),
    engine: SyncEngine(
      db: ref.read(appDatabaseProvider),
      databaseName: activeDatabase,
      syncGate: ref.read(syncGateProvider),
    ),
    api: ref.read(expensesApiProvider),
    databaseName: activeDatabase,
  );
});

final expensesListProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(expensesRepositoryProvider).watchExpenses();
});
