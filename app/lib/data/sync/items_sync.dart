import 'dart:convert';

import 'package:drift/drift.dart';

import '../local/db/app_database.dart';
import '../local/mappers/item_mappers.dart';
import '../remote/items_api.dart';
import 'sync_engine.dart';
import 'sync_handler.dart';

class ItemsSyncHandler implements SyncHandler {
  ItemsSyncHandler({required this.db, required this.api});

  final AppDatabase db;
  final ItemsApi api;

  @override
  Future<SyncPushResult> push(SyncOutboxEntry entry) async {
    final row = await db.itemsLocalDao.getByLocalId(entry.localId);
    if (row == null) {
      return SyncPushFailure('local item ${entry.localId} no longer exists');
    }

    try {
      switch (entry.opType) {
        case 'create':
          if (row.serverId != null) {
            // Already synced by an earlier drain that crashed before
            // markSynced ran - see this plan's Global Constraints on the
            // outbox's lack of an idempotency key. Echo the existing
            // state back as success instead of POSTing a duplicate.
            return SyncPushSuccess(serverId: row.serverId!, newVersion: row.version);
          }
          final json = await api.create(jsonDecode(entry.payload) as Map<String, dynamic>);
          await db.itemsLocalDao.updateItem(row.copyWith(
            serverId: Value(json['id'] as int),
            version: json['version'] as int,
            syncStatus: 'synced',
          ).toCompanion(true));
          return SyncPushSuccess(serverId: json['id'] as int, newVersion: json['version'] as int);

        case 'update':
          final serverId = row.serverId;
          if (serverId == null) {
            return SyncPushFailure('cannot update item ${entry.localId} - no serverId yet');
          }
          final json = await api.update(
            serverId,
            jsonDecode(entry.payload) as Map<String, dynamic>,
            version: entry.baseVersion ?? row.version,
          );
          await db.itemsLocalDao.updateItem(row.copyWith(
            version: json['version'] as int,
            syncStatus: 'synced',
          ).toCompanion(true));
          return SyncPushSuccess(serverId: serverId, newVersion: json['version'] as int);

        case 'delete':
          final serverId = row.serverId;
          if (serverId != null) {
            await api.delete(serverId);
          }
          return SyncPushSuccess(serverId: serverId ?? 0, newVersion: row.version);

        default:
          return SyncPushFailure('unknown opType ${entry.opType}');
      }
    } on ItemVersionConflictException catch (e) {
      await db.itemsLocalDao.updateItem(row.copyWith(syncStatus: 'conflicted').toCompanion(true));
      return SyncPushConflict(
        currentVersion: e.currentItem['version'] as int,
        currentPayloadJson: jsonEncode(e.currentItem),
      );
    } catch (e) {
      return SyncPushFailure(e.toString());
    }
  }
}

class ItemsPullHandler implements PullHandler {
  ItemsPullHandler(this.api);

  final ItemsApi api;

  @override
  Future<List<Map<String, dynamic>>> fetchAll() => api.list();
}

Future<void> mergeItemsFromServer(AppDatabase db, List<Map<String, dynamic>> remoteItems, String databaseName) async {
  final existing = await db.itemsLocalDao.allForDatabase(databaseName);
  final byServerId = {for (final row in existing) if (row.serverId != null) row.serverId!: row};

  for (final json in remoteItems) {
    final serverId = json['id'] as int;
    final existingRow = byServerId[serverId];

    if (existingRow == null) {
      await db.itemsLocalDao.insertItem(itemServerJsonToLocalCompanion(json, databaseName: databaseName));
      continue;
    }
    if (existingRow.syncStatus != 'synced') {
      // A pending local edit or an already-flagged conflict - don't let
      // the pull silently clobber it. It'll resolve on the next push (or
      // via the Conflicts screen, a future feature).
      continue;
    }
    await db.itemsLocalDao.updateItem(
      itemServerJsonToLocalCompanion(json, databaseName: databaseName, localId: existingRow.localId),
    );
  }
}

void registerItemsSync(SyncEngine engine, AppDatabase db, ItemsApi api, String activeDatabaseName) {
  engine.registerHandler('item', ItemsSyncHandler(db: db, api: api));
  engine.registerPullHandler(
    'item',
    ItemsPullHandler(api),
    (rows) => mergeItemsFromServer(db, rows, activeDatabaseName),
  );
}
