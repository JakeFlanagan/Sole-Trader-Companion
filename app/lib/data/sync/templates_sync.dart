import 'dart:convert';

import 'package:drift/drift.dart';

import '../local/db/app_database.dart';
import '../local/mappers/template_mappers.dart';
import '../remote/api_exception.dart';
import '../remote/templates_api.dart';
import 'sync_engine.dart';
import 'sync_handler.dart';

class TemplatesSyncHandler implements SyncHandler {
  TemplatesSyncHandler({required this.db, required this.api});

  final AppDatabase db;
  final TemplatesApi api;

  @override
  Future<SyncPushResult> push(SyncOutboxEntry entry) async {
    final row = await db.templatesLocalDao.getByLocalId(entry.localId);
    if (row == null) {
      return SyncPushFailure('local template ${entry.localId} no longer exists');
    }

    try {
      switch (entry.opType) {
        case 'create':
          if (row.serverId != null) {
            return SyncPushSuccess(serverId: row.serverId!, newVersion: row.version);
          }
          final json = await api.create(jsonDecode(entry.payload) as Map<String, dynamic>);
          await db.templatesLocalDao.updateTemplate(row.copyWith(
            serverId: Value(json['id'] as int),
            version: (json['version'] as num?)?.toInt() ?? 1,
            syncStatus: 'synced',
          ).toCompanion(true));
          return SyncPushSuccess(serverId: json['id'] as int, newVersion: (json['version'] as num?)?.toInt() ?? 1);

        case 'update':
          final serverId = row.serverId;
          if (serverId == null) {
            return SyncPushFailure('cannot update template ${entry.localId} - no serverId yet');
          }
          final json = await api.update(
            serverId,
            jsonDecode(entry.payload) as Map<String, dynamic>,
            version: entry.baseVersion ?? row.version,
          );
          await db.templatesLocalDao.updateTemplate(row.copyWith(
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
      await db.templatesLocalDao.updateTemplate(row.copyWith(syncStatus: 'conflicted').toCompanion(true));
      return SyncPushConflict(
        currentVersion: (e.current['version'] as num?)?.toInt() ?? row.version,
        currentPayloadJson: jsonEncode(e.current),
      );
    } catch (e) {
      return SyncPushFailure(e.toString());
    }
  }
}

class TemplatesPullHandler implements PullHandler {
  TemplatesPullHandler(this.api);

  final TemplatesApi api;

  @override
  Future<List<Map<String, dynamic>>> fetchAll() => api.list();
}

Future<void> mergeTemplatesFromServer(AppDatabase db, List<Map<String, dynamic>> remote, String databaseName) async {
  final existing = await db.templatesLocalDao.allForDatabase(databaseName);
  final byServerId = {for (final row in existing) if (row.serverId != null) row.serverId!: row};

  for (final json in remote) {
    final serverId = json['id'] as int;
    final existingRow = byServerId[serverId];

    if (existingRow == null) {
      await db.templatesLocalDao.insertTemplate(templateServerJsonToLocalCompanion(json, databaseName: databaseName));
      continue;
    }
    if (existingRow.syncStatus != 'synced') continue;
    await db.templatesLocalDao.updateTemplate(
      templateServerJsonToLocalCompanion(json, databaseName: databaseName, localId: existingRow.localId),
    );
  }
}

void registerTemplatesSync(SyncEngine engine, AppDatabase db, TemplatesApi api, String activeDatabaseName) {
  engine.registerHandler('template', TemplatesSyncHandler(db: db, api: api));
  engine.registerPullHandler(
    'template',
    TemplatesPullHandler(api),
    (rows) => mergeTemplatesFromServer(db, rows, activeDatabaseName),
  );
}
