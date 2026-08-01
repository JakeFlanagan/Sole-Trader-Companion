import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/sync_conflict.dart';
import '../local/db/app_database.dart';
import 'databases_repository.dart';
import 'items_repository.dart' show appDatabaseProvider;

extension _SyncConflictToDomain on SyncConflict {
  SyncConflictItem toDomain() {
    return SyncConflictItem(
      id: id,
      resourceType: resourceType,
      localId: localId,
      localPayload: jsonDecode(localPayload) as Map<String, dynamic>,
      serverPayload: jsonDecode(serverPayload) as Map<String, dynamic>,
      serverVersion: serverVersion,
      detectedAt: detectedAt,
    );
  }
}

/// Reads/resolves rows in the generic [SyncConflicts] table that
/// [SyncEngine.drainOutbox] writes to on every `409 version_conflict`,
/// regardless of resource type (items/expenses/templates/settings all pause
/// into the same table - see that engine's `drainOutbox`). Resolving
/// (wholesale or field-by-field) writes a new local row with the server's
/// version as the base and re-queues it via a fresh outbox entry, per the
/// design spec's Sync engine section.
class ConflictsRepository {
  ConflictsRepository({required this.db, required this.databaseName});

  final AppDatabase db;

  /// Only needed to resolve a `settings` conflict (see
  /// `_settingsDatabaseName` below) - every other resource type's row
  /// already carries its own `databaseName` column.
  final String databaseName;

  Stream<List<SyncConflictItem>> watchConflicts() {
    return db.syncOutboxDao.watchAllConflicts(databaseName).map((rows) => rows.map((r) => r.toDomain()).toList());
  }

  /// Keep the locally-edited version: re-queues the exact same local payload
  /// as a fresh outbox entry, based on the server's current version (so the
  /// retry's optimistic-concurrency check succeeds this time), then drops
  /// the conflict record. Applies to every resource type generically - the
  /// local row's own table isn't touched here, since its fields already
  /// hold the "mine" values (only its `syncStatus` needs to flip back to
  /// `pending`, which the resource-specific repository already did when the
  /// conflict was first recorded... except settings/expenses/templates rows
  /// don't get touched again here, so bump it explicitly per resource type).
  Future<void> resolveKeepMine(SyncConflictItem conflict) async {
    await _requeue(conflict, payload: conflict.localPayload);
  }

  /// Discard the local edit: overwrite local storage with the server's
  /// version instead, and drop the conflict with nothing left to sync.
  Future<void> resolveKeepTheirs(SyncConflictItem conflict) async {
    await _applyServerPayload(conflict);
    await db.syncOutboxDao.deleteConflict(conflict.id);
  }

  /// Field-by-field: [chosenFields] maps field name to whichever side's
  /// value the user picked. Any field not present in [chosenFields] falls
  /// back to the server's value (same "server wins when there's no
  /// conflicting local intent" default used for a normal inbound pull).
  Future<void> resolveFieldByField(SyncConflictItem conflict, Map<String, dynamic> chosenFields) async {
    final merged = {...conflict.serverPayload, ...chosenFields};
    await _requeue(conflict, payload: merged, localOverride: merged);
  }

  Future<void> _requeue(SyncConflictItem conflict, {required Map<String, dynamic> payload, Map<String, dynamic>? localOverride}) async {
    await _applyLocalOverride(conflict, localOverride ?? conflict.localPayload);
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: conflict.resourceType,
      localId: conflict.localId,
      opType: 'update',
      payload: jsonEncode(payload),
      baseVersion: Value(conflict.serverVersion),
      createdAt: DateTime.now().toIso8601String(),
      databaseName: Value(databaseName),
    ));
    await db.syncOutboxDao.deleteConflict(conflict.id);
  }

  Future<void> _applyLocalOverride(SyncConflictItem conflict, Map<String, dynamic> fields) async {
    switch (conflict.resourceType) {
      case 'item':
        final row = await db.itemsLocalDao.getByLocalId(conflict.localId);
        if (row == null) return;
        await db.itemsLocalDao.updateItem(row.copyWith(version: conflict.serverVersion, syncStatus: 'pending').toCompanion(true));
      case 'expense':
        final row = await db.expensesLocalDao.getByLocalId(conflict.localId);
        if (row == null) return;
        await db.expensesLocalDao
            .updateExpense(row.copyWith(version: conflict.serverVersion, syncStatus: 'pending').toCompanion(true));
      case 'template':
        final row = await db.templatesLocalDao.getByLocalId(conflict.localId);
        if (row == null) return;
        await db.templatesLocalDao
            .updateTemplate(row.copyWith(version: conflict.serverVersion, syncStatus: 'pending').toCompanion(true));
      case 'settings':
        final row = await db.settingsLocalDao.getForDatabase(_settingsDatabaseName(conflict));
        if (row == null) return;
        await db.settingsLocalDao.upsert(
          row.copyWith(version: conflict.serverVersion, syncStatus: 'pending').toCompanion(true),
        );
    }
  }

  Future<void> _applyServerPayload(SyncConflictItem conflict) async {
    switch (conflict.resourceType) {
      case 'item':
        final row = await db.itemsLocalDao.getByLocalId(conflict.localId);
        if (row == null) return;
        await db.itemsLocalDao.updateItem(row
            .copyWith(version: conflict.serverVersion, syncStatus: 'synced')
            .toCompanion(true));
      case 'expense':
        final row = await db.expensesLocalDao.getByLocalId(conflict.localId);
        if (row == null) return;
        await db.expensesLocalDao.updateExpense(
          row.copyWith(version: conflict.serverVersion, syncStatus: 'synced').toCompanion(true),
        );
      case 'template':
        final row = await db.templatesLocalDao.getByLocalId(conflict.localId);
        if (row == null) return;
        await db.templatesLocalDao.updateTemplate(
          row.copyWith(version: conflict.serverVersion, syncStatus: 'synced').toCompanion(true),
        );
      case 'settings':
        final row = await db.settingsLocalDao.getForDatabase(_settingsDatabaseName(conflict));
        if (row == null) return;
        await db.settingsLocalDao.upsert(
          row.copyWith(
            raw: jsonEncode(conflict.serverPayload),
            version: conflict.serverVersion,
            syncStatus: 'synced',
          ).toCompanion(true),
        );
    }
  }

  /// Settings rows are keyed by `databaseName`, not `localId` - conflicts
  /// for `settings` always carry `localId: 0` (see `SettingsSyncHandler`'s
  /// docstring), so the row is found by whichever database was active when
  /// this repository was constructed instead (recreated on every database
  /// switch, same as every other *Repository in this app).
  String _settingsDatabaseName(SyncConflictItem conflict) => databaseName;
}

final conflictsRepositoryProvider = Provider<ConflictsRepository>((ref) {
  final activeDatabase = ref.watch(databasesRepositoryProvider).value?.active;
  return ConflictsRepository(db: ref.read(appDatabaseProvider), databaseName: activeDatabase ?? '');
});

final conflictsListProvider = StreamProvider<List<SyncConflictItem>>((ref) {
  return ref.watch(conflictsRepositoryProvider).watchConflicts();
});
