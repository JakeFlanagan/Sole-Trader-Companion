import 'dart:convert';

import 'package:drift/drift.dart';

import '../local/db/app_database.dart';
import '../local/mappers/expense_mappers.dart';
import '../remote/api_exception.dart';
import '../remote/expenses_api.dart';
import 'sync_engine.dart';
import 'sync_handler.dart';

class ExpensesSyncHandler implements SyncHandler {
  ExpensesSyncHandler({required this.db, required this.api});

  final AppDatabase db;
  final ExpensesApi api;

  @override
  Future<SyncPushResult> push(SyncOutboxEntry entry) async {
    final row = await db.expensesLocalDao.getByLocalId(entry.localId);
    if (row == null) {
      return SyncPushFailure('local expense ${entry.localId} no longer exists');
    }

    try {
      switch (entry.opType) {
        case 'create':
          if (row.serverId != null) {
            return SyncPushSuccess(serverId: row.serverId!, newVersion: row.version);
          }
          final json = await api.create(jsonDecode(entry.payload) as Map<String, dynamic>);
          await db.expensesLocalDao.updateExpense(row.copyWith(
            serverId: Value(json['id'] as int),
            version: (json['version'] as num?)?.toInt() ?? 1,
            syncStatus: 'synced',
          ).toCompanion(true));
          return SyncPushSuccess(serverId: json['id'] as int, newVersion: (json['version'] as num?)?.toInt() ?? 1);

        case 'update':
          final serverId = row.serverId;
          if (serverId == null) {
            return SyncPushFailure('cannot update expense ${entry.localId} - no serverId yet');
          }
          final json = await api.update(
            serverId,
            jsonDecode(entry.payload) as Map<String, dynamic>,
            version: entry.baseVersion ?? row.version,
          );
          await db.expensesLocalDao.updateExpense(row.copyWith(
            version: (json['version'] as num?)?.toInt() ?? row.version,
            syncStatus: 'synced',
          ).toCompanion(true));
          return SyncPushSuccess(serverId: serverId, newVersion: (json['version'] as num?)?.toInt() ?? row.version);

        case 'delete':
          final serverId = row.serverId;
          if (serverId != null) {
            await api.delete(serverId);
          }
          return SyncPushSuccess(serverId: serverId ?? 0, newVersion: row.version);

        default:
          return SyncPushFailure('unknown opType ${entry.opType}');
      }
    } on VersionConflictException catch (e) {
      await db.expensesLocalDao.updateExpense(row.copyWith(syncStatus: 'conflicted').toCompanion(true));
      return SyncPushConflict(
        currentVersion: (e.current['version'] as num?)?.toInt() ?? row.version,
        currentPayloadJson: jsonEncode(e.current),
      );
    } catch (e) {
      return SyncPushFailure(e.toString());
    }
  }
}

class ExpensesPullHandler implements PullHandler {
  ExpensesPullHandler(this.api);

  final ExpensesApi api;

  @override
  Future<List<Map<String, dynamic>>> fetchAll() => api.list();
}

Future<void> mergeExpensesFromServer(AppDatabase db, List<Map<String, dynamic>> remote, String databaseName) async {
  final existing = await db.expensesLocalDao.allForDatabase(databaseName);
  final byServerId = {for (final row in existing) if (row.serverId != null) row.serverId!: row};

  for (final json in remote) {
    final serverId = json['id'] as int;
    final existingRow = byServerId[serverId];

    if (existingRow == null) {
      await db.expensesLocalDao.insertExpense(expenseServerJsonToLocalCompanion(json, databaseName: databaseName));
      continue;
    }
    if (existingRow.syncStatus != 'synced') continue;
    await db.expensesLocalDao.updateExpense(
      expenseServerJsonToLocalCompanion(json, databaseName: databaseName, localId: existingRow.localId),
    );
  }
}

void registerExpensesSync(SyncEngine engine, AppDatabase db, ExpensesApi api, String activeDatabaseName) {
  engine.registerHandler('expense', ExpensesSyncHandler(db: db, api: api));
  engine.registerPullHandler(
    'expense',
    ExpensesPullHandler(api),
    (rows) => mergeExpensesFromServer(db, rows, activeDatabaseName),
  );
}
