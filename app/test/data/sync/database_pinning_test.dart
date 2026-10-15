import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/api_client.dart';
import 'package:stc_frontend_flutter/data/remote/selected_database.dart';
import 'package:stc_frontend_flutter/data/sync/sync_engine.dart';
import 'package:stc_frontend_flutter/data/sync/sync_handler.dart';

/// Answers every request with `{}` after a short delay (so the request
/// really crosses async gaps, as on a network) and records which database
/// header each one carried.
class RecordingAdapter implements HttpClientAdapter {
  final List<String?> databases = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    databases.add(options.headers[databaseHeader] as String?);
    return ResponseBody.fromString(
      jsonEncode({'id': 1, 'version': 1}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A Dio wired like the real one: the tab's selected database comes from
/// [tab], read at request time.
Dio dioFor(RecordingAdapter adapter, String? Function() tab) {
  final dio = Dio(BaseOptions(baseUrl: 'https://stc.test/api/v1'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(DatabaseHeaderInterceptor(tab));
  return dio;
}

class DioPushHandler implements SyncHandler {
  DioPushHandler(this.dio);
  final Dio dio;

  @override
  Future<SyncPushResult> push(SyncOutboxEntry entry) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    await dio.post<dynamic>('/items', data: entry.payload);
    return SyncPushSuccess(serverId: 1, newVersion: 1);
  }
}

class DioPullHandler implements PullHandler {
  DioPullHandler(this.dio);
  final Dio dio;

  @override
  Future<List<Map<String, dynamic>>> fetchAll() async {
    await dio.get<dynamic>('/items');
    return [];
  }
}

Future<void> enqueue(AppDatabase db, String databaseName) {
  return db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
    resourceType: 'item',
    localId: 1,
    opType: 'update',
    payload: '{}',
    createdAt: '2026-10-15 00:00:00',
    databaseName: Value(databaseName),
  ));
}

void main() {
  late AppDatabase db;
  late RecordingAdapter adapter;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    adapter = RecordingAdapter();
  });

  tearDown(() => db.close());

  test('a queued change goes to the database it was made in, not the open one', () async {
    var tab = 'personal';
    final dio = dioFor(adapter, () => tab);
    final engine = SyncEngine(db: db, databaseName: 'shop')..registerHandler('item', DioPushHandler(dio));

    await enqueue(db, 'shop');
    tab = 'personal'; // the user switched tabs before it synced
    await engine.drainOutbox();

    expect(adapter.databases, ['shop']);
  });

  test('the database stays pinned even if the tab switches mid-request', () async {
    var tab = 'shop';
    final dio = dioFor(adapter, () => tab);
    final engine = SyncEngine(db: db, databaseName: 'shop')..registerHandler('item', DioPushHandler(dio));

    await enqueue(db, 'shop');
    final drain = engine.drainOutbox();
    tab = 'personal';
    await drain;

    expect(adapter.databases, ['shop']);
  });

  test('a pull reads from the database it merges into', () async {
    var tab = 'shop';
    final dio = dioFor(adapter, () => tab);
    final engine = SyncEngine(db: db, databaseName: 'shop')
      ..registerPullHandler('item', DioPullHandler(dio), (_) async {});

    final pull = engine.pull('item');
    tab = 'personal';
    await pull;

    expect(adapter.databases, ['shop']);
  });

  test('ordinary requests still follow the tab', () async {
    final dio = dioFor(adapter, () => 'personal');
    await dio.get<dynamic>('/items');
    expect(adapter.databases, ['personal']);
  });

  test('a legacy entry with no database falls back to the tab, as before', () async {
    final dio = dioFor(adapter, () => 'personal');
    final engine = SyncEngine(db: db)..registerHandler('item', DioPushHandler(dio));

    await enqueue(db, '');
    await engine.drainOutbox();

    expect(adapter.databases, ['personal']);
  });

  test('before logout, changes from every database sync, each to its own', () async {
    final dio = dioFor(adapter, () => 'personal');
    final engine = SyncEngine(db: db, databaseName: 'personal')..registerHandler('item', DioPushHandler(dio));

    await enqueue(db, 'shop');
    await enqueue(db, 'personal');
    await enqueue(db, 'market');
    final summary = await engine.drainAllDatabases();

    expect(summary.synced, 3);
    expect(adapter.databases, ['shop', 'personal', 'market']);
    expect(await db.syncOutboxDao.unsentCount(), 0);
  });

  test('syncing every database leaves other resource types for their own engine', () async {
    final dio = dioFor(adapter, () => 'personal');
    final engine = SyncEngine(db: db, databaseName: 'personal')..registerHandler('item', DioPushHandler(dio));

    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'expense',
      localId: 1,
      opType: 'create',
      payload: '{}',
      createdAt: '2026-10-15 00:00:00',
      databaseName: const Value('shop'),
    ));
    await engine.drainAllDatabases();

    final rows = await db.select(db.syncOutboxEntries).get();
    expect(rows.single.lastError, isNull);
    expect(await db.syncOutboxDao.unsentCount(), 1);
  });

  test('wipe() empties every table', () async {
    await enqueue(db, 'shop');
    await db.wipe();
    expect(await db.syncOutboxDao.unsentCount(), 0);
  });
}
