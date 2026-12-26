import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/templates_api.dart';
import 'package:stc_frontend_flutter/data/sync/sync_engine.dart';
import 'package:stc_frontend_flutter/data/sync/sync_handler.dart';
import 'package:stc_frontend_flutter/data/sync/templates_sync.dart';

class FakeTemplatesApi implements TemplatesApi {
  final List<String> calls = [];
  List<Map<String, dynamic>> nextList = const [];
  Map<String, dynamic>? nextCreated;
  Map<String, dynamic>? nextUpdated;
  Object? nextError;

  @override
  Future<List<Map<String, dynamic>>> list() async {
    calls.add('list');
    return nextList;
  }

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> fields) async {
    calls.add('create');
    if (nextError != null) throw nextError!;
    return nextCreated!;
  }

  @override
  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> fields, {required int version}) async {
    calls.add('update');
    if (nextError != null) throw nextError!;
    return nextUpdated!;
  }

  @override
  Future<void> delete(int id) async {
    calls.add('delete');
    if (nextError != null) throw nextError!;
  }
}

Future<int> insertLocalTemplate(AppDatabase db, {String syncStatus = 'pending', int? serverId, String category = 'Retro Gaming'}) {
  return db.templatesLocalDao.insertTemplate(LocalTemplatesCompanion.insert(
    databaseName: 'clearout',
    category: Value(category),
    serverId: Value(serverId),
    syncStatus: Value(syncStatus),
    createdAt: '2026-01-01 00:00:00',
  ));
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  test('a create op calls TemplatesApi.create and writes serverId/version/synced back', () async {
    final localId = await insertLocalTemplate(db);
    final api = FakeTemplatesApi()..nextCreated = {'id': 501, 'category': 'Retro Gaming', 'version': 1};
    final handler = TemplatesSyncHandler(db: db, api: api);
    final entry = SyncOutboxEntry(
      id: 1, resourceType: 'template', localId: localId, opType: 'create',
      payload: '{"category":"Retro Gaming"}', baseVersion: null, status: 'pending', lastError: null,
      createdAt: '2026-01-01 00:00:00',
      databaseName: '',
    );

    final result = await handler.push(entry);

    expect(result, isA<SyncPushSuccess>());
    final row = await db.templatesLocalDao.getByLocalId(localId);
    expect(row!.serverId, 501);
    expect(row.syncStatus, 'synced');
  });

  test('a version conflict maps to SyncPushConflict and marks the row conflicted', () async {
    final localId = await insertLocalTemplate(db, serverId: 5, syncStatus: 'pending');
    final api = FakeTemplatesApi()
      ..nextError = const VersionConflictException({'id': 5, 'category': 'Server Wins', 'version': 9});
    final handler = TemplatesSyncHandler(db: db, api: api);
    final entry = SyncOutboxEntry(
      id: 1, resourceType: 'template', localId: localId, opType: 'update',
      payload: '{"category":"Mine"}', baseVersion: 3, status: 'pending', lastError: null,
      createdAt: '2026-01-01 00:00:00',
      databaseName: '',
    );

    final result = await handler.push(entry) as SyncPushConflict;

    expect(result.currentVersion, 9);
    final row = await db.templatesLocalDao.getByLocalId(localId);
    expect(row!.syncStatus, 'conflicted');
  });

  test('mergeTemplatesFromServer inserts a new remote template not seen locally', () async {
    await mergeTemplatesFromServer(db, [
      {'id': 100, 'category': 'Brand New', 'text': 'Hello', 'version': 1},
    ], 'clearout');

    final rows = await db.templatesLocalDao.allForDatabase('clearout');
    expect(rows.single.category, 'Brand New');
    expect(rows.single.serverId, 100);
  });

  test('registerTemplatesSync wires push and pull into the engine under resourceType "template"', () async {
    final api = FakeTemplatesApi()..nextCreated = {'id': 1, 'category': 'X', 'version': 1};
    final engine = SyncEngine(db: db);
    registerTemplatesSync(engine, db, api, 'clearout');
    final localId = await insertLocalTemplate(db);
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'template', localId: localId, opType: 'create', payload: '{}',
      createdAt: '2026-01-01 00:00:00',
    ));

    final summary = await engine.drainOutbox();

    expect(summary.synced, 1);
    expect(api.calls, contains('create'));
  });
}
