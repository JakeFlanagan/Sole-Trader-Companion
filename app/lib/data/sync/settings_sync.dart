import 'dart:convert';

import 'package:drift/drift.dart';

import '../local/db/app_database.dart';
import '../remote/api_exception.dart';
import '../remote/settings_api.dart';
import 'sync_engine.dart';
import 'sync_handler.dart';

/// Unlike items/expenses/templates, there is exactly one settings row per
/// backend "database" (keyed by `databaseName`, not an autoincrement local
/// id) - so this handler is bound to one [databaseName] at construction
/// (mirrors how `ItemsRepository`/`ExpensesRepository` are themselves
/// recreated whenever the active database changes) and ignores
/// [SyncOutboxEntry.localId] entirely; every settings outbox entry uses the
/// fixed placeholder `0` for it (see `SettingsRepository.save`).
class SettingsSyncHandler implements SyncHandler {
  SettingsSyncHandler({required this.db, required this.api, required this.databaseName});

  final AppDatabase db;
  final SettingsApi api;
  final String databaseName;

  @override
  Future<SyncPushResult> push(SyncOutboxEntry entry) async {
    final row = await db.settingsLocalDao.getForDatabase(databaseName);
    if (row == null) {
      return SyncPushFailure('local settings for $databaseName no longer exist');
    }

    try {
      final changes = jsonDecode(entry.payload) as Map<String, dynamic>;
      final result = await api.update(changes, version: entry.baseVersion ?? row.version);
      final newVersion = (result['version'] as num?)?.toInt() ?? row.version;
      final merged = {...jsonDecode(row.raw) as Map<String, dynamic>, ...changes};
      await db.settingsLocalDao.upsert(LocalSettingsCompanion(
        databaseName: Value(databaseName),
        raw: Value(jsonEncode(merged)),
        version: Value(newVersion),
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ));
      return SyncPushSuccess(serverId: 0, newVersion: newVersion);
    } on VersionConflictException catch (e) {
      await db.settingsLocalDao.upsert(row.copyWith(syncStatus: 'conflicted').toCompanion(true));
      return SyncPushConflict(
        currentVersion: (e.current['version'] as num?)?.toInt() ?? row.version,
        currentPayloadJson: jsonEncode(e.current),
      );
    } catch (e) {
      return SyncPushFailure(e.toString());
    }
  }
}

class SettingsPullHandler implements PullHandler {
  SettingsPullHandler(this.api);

  final SettingsApi api;

  @override
  Future<List<Map<String, dynamic>>> fetchAll() async => [await api.get()];
}

Future<void> mergeSettingsFromServer(AppDatabase db, List<Map<String, dynamic>> remote, String databaseName) async {
  if (remote.isEmpty) return;
  final json = remote.single;
  final existing = await db.settingsLocalDao.getForDatabase(databaseName);
  if (existing != null && existing.syncStatus != 'synced') {
    // A pending local edit or an already-flagged conflict - don't let the
    // pull silently clobber it (same rule as items/expenses/templates).
    return;
  }
  await db.settingsLocalDao.upsert(LocalSettingsCompanion(
    databaseName: Value(databaseName),
    raw: Value(jsonEncode(json)),
    version: Value((json['version'] as num?)?.toInt() ?? 1),
    syncStatus: const Value('synced'),
    updatedAt: Value(DateTime.now().toIso8601String()),
  ));
}

void registerSettingsSync(SyncEngine engine, AppDatabase db, SettingsApi api, String activeDatabaseName) {
  engine.registerHandler('settings', SettingsSyncHandler(db: db, api: api, databaseName: activeDatabaseName));
  engine.registerPullHandler(
    'settings',
    SettingsPullHandler(api),
    (rows) => mergeSettingsFromServer(db, rows, activeDatabaseName),
  );
}
