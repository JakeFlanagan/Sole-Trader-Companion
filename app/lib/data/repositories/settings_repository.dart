import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/app_settings.dart';
import '../local/db/app_database.dart';
import '../remote/api_client.dart';
import '../remote/settings_api.dart';
import '../sync/settings_sync.dart';
import '../sync/sync_engine.dart';
import '../sync/sync_gate.dart';
import 'databases_repository.dart';
import 'items_repository.dart' show appDatabaseProvider;

final settingsApiProvider = Provider<SettingsApi>((ref) => DioSettingsApi(ref.watch(apiClientProvider)));

/// Unlike Expenses/Templates (many rows, list-shaped), Settings is one
/// object per database - modeled as an [AsyncNotifier] (like
/// [DatabasesRepository]) rather than a Drift-`Stream`-backed repository,
/// since there's no list to watch, just one current value plus loading/error
/// states around save().
class SettingsRepository extends AsyncNotifier<AppSettings> {
  AppDatabase get _db => ref.read(appDatabaseProvider);
  SettingsApi get _api => ref.read(settingsApiProvider);
  SyncGate get _gate => ref.read(syncGateProvider);
  SyncEngine? _engine;

  SyncEngine _syncEngineFor(String databaseName) {
    return _engine ??= SyncEngine(db: _db, databaseName: databaseName, syncGate: _gate)
      ..registerHandler('settings', SettingsSyncHandler(db: _db, api: _api, databaseName: databaseName));
  }

  @override
  Future<AppSettings> build() async {
    // Awaiting (not just reading) the active database - watching only
    // `.value` here would race build()'s very first run against
    // databasesRepositoryProvider's own still-in-flight fetch, silently
    // reading/writing under databaseName '' instead of the real one.
    final databaseName = (await ref.watch(databasesRepositoryProvider.future)).active ?? '';
    final local = await _db.settingsLocalDao.getForDatabase(databaseName);
    if (local != null) {
      // Show the cached snapshot immediately, then refresh from the server
      // in the background - the same "local data first" convention as
      // every other repository in this app. Tracked through _gate (not
      // just fire-and-forget) so a logout mid-refresh can wait for this to
      // land before ending the session - see SyncGate's docstring.
      unawaited(_gate.track(() => _pullFromServer(databaseName)));
      return AppSettings(raw: jsonDecode(local.raw) as Map<String, dynamic>, version: local.version);
    }
    final json = await _api.get();
    await _db.settingsLocalDao.upsert(LocalSettingsCompanion(
      databaseName: Value(databaseName),
      raw: Value(jsonEncode(json)),
      version: Value((json['version'] as num?)?.toInt() ?? 1),
      syncStatus: const Value('synced'),
      updatedAt: Value(DateTime.now().toIso8601String()),
    ));
    return AppSettings(raw: json, version: (json['version'] as num?)?.toInt() ?? 1);
  }

  Future<void> _pullFromServer(String databaseName) async {
    try {
      final json = await _api.get();
      final existing = await _db.settingsLocalDao.getForDatabase(databaseName);
      if (existing != null && existing.syncStatus != 'synced') return;
      await _db.settingsLocalDao.upsert(LocalSettingsCompanion(
        databaseName: Value(databaseName),
        raw: Value(jsonEncode(json)),
        version: Value((json['version'] as num?)?.toInt() ?? 1),
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ));
      state = AsyncData(AppSettings(raw: json, version: (json['version'] as num?)?.toInt() ?? 1));
    } catch (_) {
      // Offline is expected here - the cached snapshot returned by build()
      // above stays as-is.
    }
  }

  /// Persists [changes] (a partial map of top-level settings keys) - saved
  /// locally immediately (optimistic) and queued for the outbox, same
  /// pattern as every other repository's write path.
  Future<void> save(Map<String, dynamic> changes) async {
    final current = state.value;
    if (current == null) return;
    final databaseName = (await ref.read(databasesRepositoryProvider.future)).active ?? '';
    final merged = current.copyWithRaw(changes);
    await _db.settingsLocalDao.upsert(LocalSettingsCompanion(
      databaseName: Value(databaseName),
      raw: Value(jsonEncode(merged.raw)),
      version: Value(current.version),
      syncStatus: const Value('pending'),
      updatedAt: Value(DateTime.now().toIso8601String()),
    ));
    await _db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'settings',
      localId: 0,
      opType: 'update',
      payload: jsonEncode(changes),
      baseVersion: Value(current.version),
      createdAt: DateTime.now().toIso8601String(),
      databaseName: Value(databaseName),
    ));
    state = AsyncData(merged);
    try {
      await _syncEngineFor(databaseName).drainOutbox();
      final row = await _db.settingsLocalDao.getForDatabase(databaseName);
      if (row != null) {
        state = AsyncData(AppSettings(raw: jsonDecode(row.raw) as Map<String, dynamic>, version: row.version));
      }
    } catch (_) {
      // Offline - stays queued in the outbox, drained by a later sync.
    }
  }
}

final settingsRepositoryProvider = AsyncNotifierProvider<SettingsRepository, AppSettings>(SettingsRepository.new);
