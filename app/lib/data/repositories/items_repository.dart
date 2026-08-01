import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/db/app_database.dart';
import '../local/mappers/item_mappers.dart';
import '../remote/api_client.dart';
import '../remote/items_api.dart';
import '../sync/items_sync.dart';
import '../sync/sync_engine.dart';
import '../sync/sync_gate.dart';
import '../../domain/item.dart';
import 'auth_repository.dart';
import 'databases_repository.dart';

extension LocalItemToDomain on LocalItem {
  Item toItem() => itemFromLocalRow(this);
}

class ItemsRepository {
  ItemsRepository({
    required this.db,
    required this.engine,
    required this.api,
    required this.databaseName,
  }) {
    registerItemsSync(engine, db, api, databaseName);
  }

  final AppDatabase db;
  final SyncEngine engine;
  final ItemsApi api;
  final String databaseName;

  Stream<List<Item>> watchItems() {
    return db.itemsLocalDao.watchAllForDatabase(databaseName).map((rows) => rows.map((r) => r.toItem()).toList());
  }

  Future<int> createItem(Item draft) async {
    final now = DateTime.now().toIso8601String();
    // Deliberately NOT itemToLocalCompanion(draft) here: that mapper sets
    // `localId: Value(draft.localId)` (0, the domain object's required-but-
    // meaningless placeholder for not-yet-created items), which would tell
    // Drift to insert an explicit row id of 0 instead of letting
    // autoincrement assign a real one. Build the insert companion directly
    // via the `.insert()` factory instead, which never takes localId at
    // all - the same pattern every Task-1-4 Drift test in the previous
    // plan already uses for inserts.
    final localId = await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: databaseName,
      name: draft.name,
      primaryStatus: Value(draft.primaryStatus),
      subStatus: Value(draft.subStatus),
      listedOn: Value(jsonEncode(draft.listedOn)),
      soldOn: Value(draft.soldOn),
      buyerName: Value(draft.buyerName),
      costPrice: Value(draft.costPrice),
      salePrice: Value(draft.salePrice),
      fees: Value(draft.fees),
      shippingCost: Value(draft.shippingCost),
      shippingMethod: Value(draft.shippingMethod),
      packed: Value(draft.packed),
      hasPhotos: Value(draft.hasPhotos),
      trackingRef: Value(draft.trackingRef),
      returnTrackingRef: Value(draft.returnTrackingRef),
      returnShippingMethod: Value(draft.returnShippingMethod),
      returnShippingCost: Value(draft.returnShippingCost),
      source: Value(draft.source),
      notes: Value(draft.notes),
      syncStatus: const Value('pending'),
      createdAt: now,
      updatedAt: now,
    ));
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: localId,
      opType: 'create',
      payload: jsonEncode(itemToServerFields(draft)),
      createdAt: now,
      databaseName: Value(databaseName),
    ));
    return localId;
  }

  Future<void> updateItem(Item item, {required Map<String, dynamic> changedFields}) async {
    final current = (await db.itemsLocalDao.getByLocalId(item.localId))!;
    await db.itemsLocalDao.updateItem(
      itemToLocalCompanion(item).copyWith(syncStatus: const Value('pending')),
    );
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: item.localId,
      opType: 'update',
      payload: jsonEncode(itemToServerFields(item)),
      baseVersion: Value(current.version),
      createdAt: DateTime.now().toIso8601String(),
      databaseName: Value(databaseName),
    ));
  }

  Future<void> deleteItem(int localId) async {
    final row = (await db.itemsLocalDao.getByLocalId(localId))!;
    final now = DateTime.now().toIso8601String();
    await db.itemsLocalDao.updateItem(row.copyWith(deletedAt: now, syncStatus: 'pending').toCompanion(true));
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: localId,
      opType: 'delete',
      payload: '{}',
      createdAt: now,
      databaseName: Value(databaseName),
    ));
  }

  // `fields` (Task 5 addition): forwarded straight through to
  // ItemsApi.advance, which already accepts an optional fields map for
  // the retry-after-missing-fields flow (the backend's 409 response tells
  // the caller which fields are required, and the caller is expected to
  // resubmit `advance` with those fields filled in). Kept optional so
  // every pre-existing no-arg call site (and Task 4's tests) is
  // unaffected.
  Future<Item> advanceItem(int localId, {Map<String, dynamic> fields = const {}}) async {
    var row = (await db.itemsLocalDao.getByLocalId(localId))!;
    if (row.serverId == null) {
      // A freshly-created item has no serverId until its `create` outbox
      // entry drains. Give it one chance to sync right now (this item's own
      // pending create should be in the outbox) before giving up - see
      // Finding 1 of the final whole-branch review.
      await syncNow();
      row = (await db.itemsLocalDao.getByLocalId(localId))!;
    }
    final serverId = row.serverId;
    if (serverId == null) {
      throw ItemNotSyncedException();
    }
    final json = await api.advance(serverId, fields: fields);
    final companion = itemServerJsonToLocalCompanion(json, databaseName: databaseName, localId: localId);
    await db.itemsLocalDao.updateItem(companion);
    return itemFromLocalRow((await db.itemsLocalDao.getByLocalId(localId))!);
  }

  Future<int> batchUpdate(List<int> serverIds, Map<String, dynamic> updates) async {
    final count = await api.batchUpdate(serverIds, updates);
    // The batch endpoint only returns {ok, count}, no item bodies - so we
    // can't tell from the response alone which serverIds actually changed.
    // Reconcile every id the client asked for using the exact `updates` map
    // it sent, rather than waiting for a future full pull (Finding 3).
    for (final serverId in serverIds) {
      final row = await db.itemsLocalDao.getByServerId(serverId);
      if (row == null) continue;
      await db.itemsLocalDao.updateItem(
        applyBatchUpdateToLocalRow(row, updates, databaseName: databaseName),
      );
    }
    return count;
  }

  /// Backfills `paid_date` on an item already Sold/Paid (the Tax screen's
  /// "unaccounted paid items" fix-up - see API.md's
  /// `POST /items/<id>/paid-date`), without touching anything else on the
  /// item. Requires a synced `serverId` (same "sync once first" gate as
  /// [advanceItem] - there's nothing offline-queueable about a route that
  /// isn't `PUT`/outbox-shaped).
  Future<Item> setPaidDate(int localId, String paidDate) async {
    final row = (await db.itemsLocalDao.getByLocalId(localId))!;
    final serverId = row.serverId;
    if (serverId == null) {
      throw ItemNotSyncedException();
    }
    final json = await api.setPaidDate(serverId, paidDate);
    final companion = itemServerJsonToLocalCompanion(json, databaseName: databaseName, localId: localId);
    await db.itemsLocalDao.updateItem(companion);
    return itemFromLocalRow((await db.itemsLocalDao.getByLocalId(localId))!);
  }

  Future<void> syncNow() => engine.drainOutbox();

  /// Pulls the full remote item list and merges it into local rows. Not
  /// currently exposed by `SyncEngine` at the repository level - added so
  /// screens (see `ItemsListScreen`'s sync-on-open) can trigger a pull
  /// without reaching into `engine` directly.
  Future<void> pullFromServer() => engine.pull('item');

  Future<int> _requireServerId(int localId) async {
    final row = (await db.itemsLocalDao.getByLocalId(localId))!;
    final serverId = row.serverId;
    if (serverId == null) throw ItemNotSyncedException();
    return serverId;
  }

  /// The Item Editor's Activity log section - read-only server history, no
  /// local mirror (same "online-only" rationale as [advanceItem]/
  /// [setPaidDate]: this is a small, server-computed audit trail the editor
  /// only ever displays, not something worth outbox-queueing).
  Future<List<Map<String, dynamic>>> getLog(int localId) async {
    return api.getLog(await _requireServerId(localId));
  }

  Future<void> postLog(int localId, String note) async {
    await api.postLog(await _requireServerId(localId), note);
  }

  Future<List<Map<String, dynamic>>> getPrices(int localId) async {
    return api.getPrices(await _requireServerId(localId));
  }

  Future<List<Map<String, dynamic>>> getSales(int localId) async {
    return api.getSales(await _requireServerId(localId));
  }

  Future<void> updateSaleReturnShippingCost(int localId, int saleId, double returnShippingCost) async {
    await api.updateSaleReturnShippingCost(await _requireServerId(localId), saleId, returnShippingCost);
  }

  /// Refreshes every listed platform's date to today and clears
  /// `reduced_at`, without changing status - see API.md's
  /// `POST /items/<id>/relist-platforms`.
  Future<Item> relistPlatforms(int localId) async {
    final json = await api.relistPlatforms(await _requireServerId(localId));
    await db.itemsLocalDao.updateItem(itemServerJsonToLocalCompanion(json, databaseName: databaseName, localId: localId));
    return itemFromLocalRow((await db.itemsLocalDao.getByLocalId(localId))!);
  }

  Future<Item> resetRelistedCount(int localId) async {
    final json = await api.resetRelistedCount(await _requireServerId(localId));
    await db.itemsLocalDao.updateItem(itemServerJsonToLocalCompanion(json, databaseName: databaseName, localId: localId));
    return itemFromLocalRow((await db.itemsLocalDao.getByLocalId(localId))!);
  }

  /// Bulk-creates items from a pasted/uploaded CSV (the Inventory tab's
  /// "Import CSV" button) via `POST /items/import`, then pulls the newly
  /// created rows into the local DB so they show up without a manual sync.
  /// Returns the raw `{created, skipped}` response for the UI to summarize.
  Future<Map<String, dynamic>> importCsv(String content) async {
    final result = await api.importCsv(content);
    await pullFromServer();
    return result;
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  // read, not watch: this provider is explicitly invalidated (along with
  // every other per-account provider) on every auth transition - see
  // router.dart's _invalidateUserScopedProviders - so it doesn't need to
  // react to authRepositoryProvider on its own too.
  final authState = ref.read(authRepositoryProvider).value;
  final accountKey = authState is AuthStateAuthenticated ? authState.accountKey : '';
  final db = AppDatabase.forAccount(accountKey);
  ref.onDispose(db.close);
  return db;
});

final itemsApiProvider = Provider<ItemsApi>((ref) => DioItemsApi(ref.watch(apiClientProvider)));

final itemsRepositoryProvider = Provider<ItemsRepository>((ref) {
  final activeDatabase = ref.watch(databasesRepositoryProvider).value?.active ?? '';
  return ItemsRepository(
    db: ref.read(appDatabaseProvider),
    engine: SyncEngine(
      db: ref.read(appDatabaseProvider),
      databaseName: activeDatabase,
      syncGate: ref.read(syncGateProvider),
    ),
    api: ref.read(itemsApiProvider),
    databaseName: activeDatabase,
  );
});

final itemsListProvider = StreamProvider<List<Item>>((ref) {
  return ref.watch(itemsRepositoryProvider).watchItems();
});
