import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/repositories/templates_repository.dart';
import 'package:stc_frontend_flutter/data/sync/sync_engine.dart';
import 'package:stc_frontend_flutter/domain/listing_template.dart';

import '../sync/templates_sync_test.dart' show FakeTemplatesApi;

ListingTemplate _draft({String category = 'Retro Gaming'}) {
  return ListingTemplate(
    localId: 0, serverId: null, databaseName: 'clearout', version: 1, syncStatus: 'pending',
    category: category, text: 'Some reusable text', deletedAt: '', createdAt: '2026-01-01 00:00:00',
  );
}

void main() {
  late AppDatabase db;
  late FakeTemplatesApi api;
  late TemplatesRepository repo;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    api = FakeTemplatesApi();
    repo = TemplatesRepository(db: db, engine: SyncEngine(db: db, databaseName: 'clearout'), api: api, databaseName: 'clearout');
  });

  tearDown(() => db.close());

  test('createTemplate writes locally and enqueues a create outbox entry', () async {
    final localId = await repo.createTemplate(_draft(category: 'New'));

    final row = await db.templatesLocalDao.getByLocalId(localId);
    expect(row!.category, 'New');
    expect(row.syncStatus, 'pending');
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    expect(pending.single.opType, 'create');
    expect(pending.single.resourceType, 'template');
  });

  test('updateTemplate writes locally and enqueues an update outbox entry with baseVersion', () async {
    final localId = await repo.createTemplate(_draft());
    final row = (await db.templatesLocalDao.getByLocalId(localId))!;

    await repo.updateTemplate(row.toTemplate().copyWith(text: 'Updated text'));

    final updated = await db.templatesLocalDao.getByLocalId(localId);
    expect(updated!.templateText, 'Updated text');
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    final updateEntry = pending.firstWhere((e) => e.opType == 'update');
    expect(updateEntry.baseVersion, row.version);
  });

  test('deleteTemplate soft-deletes locally and enqueues a delete outbox entry', () async {
    final localId = await repo.createTemplate(_draft());

    await repo.deleteTemplate(localId);

    final row = await db.templatesLocalDao.getByLocalId(localId);
    expect(row!.deletedAt, isNotEmpty);
    final pending = await db.syncOutboxDao.pendingEntries('clearout');
    expect(pending.any((e) => e.opType == 'delete' && e.localId == localId), isTrue);
  });

  test('watchTemplates emits templates for the active database as they are created', () async {
    final emissions = <int>[];
    final sub = repo.watchTemplates().listen((templates) => emissions.add(templates.length));
    await Future<void>.delayed(Duration.zero);

    await repo.createTemplate(_draft());
    await Future<void>.delayed(Duration.zero);

    expect(emissions, [0, 1]);
    await sub.cancel();
  });
}
