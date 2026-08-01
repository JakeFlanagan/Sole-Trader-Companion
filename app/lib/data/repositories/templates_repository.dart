import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/listing_template.dart';
import '../local/db/app_database.dart';
import '../local/mappers/template_mappers.dart';
import '../remote/api_client.dart';
import '../remote/templates_api.dart';
import '../sync/sync_engine.dart';
import '../sync/sync_gate.dart';
import '../sync/templates_sync.dart';
import 'databases_repository.dart';
import 'items_repository.dart' show appDatabaseProvider;

extension LocalTemplateToDomain on LocalTemplate {
  ListingTemplate toTemplate() => templateFromLocalRow(this);
}

class TemplatesRepository {
  TemplatesRepository({
    required this.db,
    required this.engine,
    required this.api,
    required this.databaseName,
  }) {
    registerTemplatesSync(engine, db, api, databaseName);
  }

  final AppDatabase db;
  final SyncEngine engine;
  final TemplatesApi api;
  final String databaseName;

  Stream<List<ListingTemplate>> watchTemplates() {
    return db.templatesLocalDao
        .watchAllForDatabase(databaseName)
        .map((rows) => rows.map((r) => r.toTemplate()).toList());
  }

  Future<int> createTemplate(ListingTemplate draft) async {
    final now = DateTime.now().toIso8601String();
    final localId = await db.templatesLocalDao.insertTemplate(LocalTemplatesCompanion.insert(
      databaseName: databaseName,
      category: Value(draft.category),
      templateText: Value(draft.text),
      syncStatus: const Value('pending'),
      createdAt: now,
    ));
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'template',
      localId: localId,
      opType: 'create',
      payload: jsonEncode(templateToServerFields(draft)),
      createdAt: now,
      databaseName: Value(databaseName),
    ));
    return localId;
  }

  Future<void> updateTemplate(ListingTemplate template) async {
    final current = (await db.templatesLocalDao.getByLocalId(template.localId))!;
    await db.templatesLocalDao.updateTemplate(
      templateToLocalCompanion(template).copyWith(syncStatus: const Value('pending')),
    );
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'template',
      localId: template.localId,
      opType: 'update',
      payload: jsonEncode(templateToServerFields(template)),
      baseVersion: Value(current.version),
      createdAt: DateTime.now().toIso8601String(),
      databaseName: Value(databaseName),
    ));
  }

  Future<void> deleteTemplate(int localId) async {
    final row = (await db.templatesLocalDao.getByLocalId(localId))!;
    final now = DateTime.now().toIso8601String();
    await db.templatesLocalDao.updateTemplate(row.copyWith(deletedAt: now, syncStatus: 'pending').toCompanion(true));
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'template',
      localId: localId,
      opType: 'delete',
      payload: '{}',
      createdAt: now,
      databaseName: Value(databaseName),
    ));
  }

  Future<void> syncNow() => engine.drainOutbox();

  Future<void> pullFromServer() => engine.pull('template');
}

final templatesApiProvider = Provider<TemplatesApi>((ref) => DioTemplatesApi(ref.watch(apiClientProvider)));

final templatesRepositoryProvider = Provider<TemplatesRepository>((ref) {
  final activeDatabase = ref.watch(databasesRepositoryProvider).value?.active ?? '';
  return TemplatesRepository(
    db: ref.read(appDatabaseProvider),
    engine: SyncEngine(
      db: ref.read(appDatabaseProvider),
      databaseName: activeDatabase,
      syncGate: ref.read(syncGateProvider),
    ),
    api: ref.read(templatesApiProvider),
    databaseName: activeDatabase,
  );
});

final templatesListProvider = StreamProvider<List<ListingTemplate>>((ref) {
  return ref.watch(templatesRepositoryProvider).watchTemplates();
});
