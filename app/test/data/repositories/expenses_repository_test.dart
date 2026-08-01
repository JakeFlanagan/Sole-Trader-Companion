import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/repositories/expenses_repository.dart';
import 'package:stc_frontend_flutter/data/sync/sync_engine.dart';
import 'package:stc_frontend_flutter/domain/expense.dart';

import '../sync/expenses_sync_test.dart' show FakeExpensesApi;

Expense _draft({String description = 'Packaging tape'}) {
  return Expense(
    localId: 0, serverId: null, databaseName: 'clearout', version: 1, syncStatus: 'pending',
    description: description, category: 'Supplies', amount: 4.5, expenseDate: '2026-01-01',
    notes: '', deletedAt: '', createdAt: '2026-01-01 00:00:00', updatedAt: '2026-01-01 00:00:00',
  );
}

void main() {
  late AppDatabase db;
  late FakeExpensesApi api;
  late ExpensesRepository repo;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    api = FakeExpensesApi();
    repo = ExpensesRepository(db: db, engine: SyncEngine(db: db, databaseName: 'clearout'), api: api, databaseName: 'clearout');
  });

  tearDown(() => db.close());

  test('watchExpenses emits expenses for the active database as they are created', () async {
    final emissions = <int>[];
    final sub = repo.watchExpenses().listen((expenses) => emissions.add(expenses.length));
    await Future<void>.delayed(Duration.zero);

    await repo.createExpense(_draft());
    await Future<void>.delayed(Duration.zero);

    expect(emissions, [0, 1]);
    await sub.cancel();
  });

  test('createExpense writes locally and enqueues a create outbox entry', () async {
    final localId = await repo.createExpense(_draft(description: 'New'));

    final row = await db.expensesLocalDao.getByLocalId(localId);
    expect(row!.description, 'New');
    expect(row.syncStatus, 'pending');
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    expect(pending.single.opType, 'create');
    expect(pending.single.resourceType, 'expense');
  });

  test('updateExpense writes locally and enqueues an update outbox entry with baseVersion', () async {
    final localId = await repo.createExpense(_draft());
    final row = (await db.expensesLocalDao.getByLocalId(localId))!;

    await repo.updateExpense(row.toExpense().copyWith(description: 'Renamed'));

    final updated = await db.expensesLocalDao.getByLocalId(localId);
    expect(updated!.description, 'Renamed');
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    final updateEntry = pending.firstWhere((e) => e.opType == 'update');
    expect(updateEntry.baseVersion, row.version);
  });

  test('deleteExpense soft-deletes locally and enqueues a delete outbox entry', () async {
    final localId = await repo.createExpense(_draft());

    await repo.deleteExpense(localId);

    final row = await db.expensesLocalDao.getByLocalId(localId);
    expect(row!.deletedAt, isNotEmpty);
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    expect(pending.any((e) => e.opType == 'delete' && e.localId == localId), isTrue);
  });

  test('syncNow drains the outbox via the injected engine', () async {
    api.nextCreated = {'id': 1, 'description': 'X', 'version': 1};
    await repo.createExpense(_draft());

    await repo.syncNow();

    expect(api.calls, contains('create'));
    expect(await db.syncOutboxDao.pendingEntries('clearout'), isEmpty);
  });
}
