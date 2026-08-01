import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/remote/settings_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/settings_repository.dart';

import 'databases_repository_test.dart' show FakeDatabasesApi;

class FakeSettingsApi implements SettingsApi {
  final List<String> calls = [];
  Map<String, dynamic> nextGet = {'account_type': 'personal', 'currency_symbol': '£', 'version': 1};
  Map<String, dynamic>? nextUpdateResult;
  Object? nextError;

  @override
  Future<Map<String, dynamic>> get() async {
    calls.add('get');
    return nextGet;
  }

  @override
  Future<Map<String, dynamic>> update(Map<String, dynamic> fields, {required int version}) async {
    calls.add('update');
    if (nextError != null) throw nextError!;
    return nextUpdateResult!;
  }
}

void main() {
  late AppDatabase db;
  late FakeSettingsApi settingsApi;
  late FakeDatabasesApi databasesApi;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    settingsApi = FakeSettingsApi();
    databasesApi = FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      settingsApiProvider.overrideWithValue(settingsApi),
      databasesApiProvider.overrideWithValue(databasesApi),
    ]);
  });

  tearDown(() {
    container.dispose();
    return db.close();
  });

  test('build() fetches from the API and caches locally when nothing is cached yet', () async {
    settingsApi.nextGet = {'account_type': 'business', 'currency_symbol': r'$', 'version': 3};

    final settings = await container.read(settingsRepositoryProvider.future);

    expect(settings.accountType, 'business');
    expect(settings.currencySymbol, r'$');
    final row = await db.settingsLocalDao.getForDatabase('clearout');
    expect(row!.version, 3);
  });

  test('build() prefers the cached local row when one already exists', () async {
    await db.settingsLocalDao.upsert(LocalSettingsCompanion.insert(
      databaseName: 'clearout',
      raw: const Value('{"account_type":"personal","currency_symbol":"£"}'),
      version: const Value(7),
      syncStatus: const Value('synced'),
    ));

    final settings = await container.read(settingsRepositoryProvider.future);

    expect(settings.version, 7);
  });

  test('save() persists optimistically, queues an outbox entry, and drains it', () async {
    settingsApi.nextGet = {'account_type': 'personal', 'currency_symbol': '£', 'version': 1};
    await container.read(settingsRepositoryProvider.future);
    settingsApi.nextUpdateResult = {'ok': true, 'version': 2};

    await container.read(settingsRepositoryProvider.notifier).save({'currency_symbol': r'$'});

    expect(settingsApi.calls, contains('update'));
    final state = container.read(settingsRepositoryProvider);
    expect(state.value?.currencySymbol, r'$');
    expect(state.value?.version, 2);
    expect(await db.syncOutboxDao.pendingEntries('clearout'), isEmpty);
  });

  test('save() offline leaves the change queued in the outbox without losing the optimistic value', () async {
    await container.read(settingsRepositoryProvider.future);
    settingsApi.nextError = const ApiException('offline');

    await container.read(settingsRepositoryProvider.notifier).save({'currency_symbol': r'€'});

    final state = container.read(settingsRepositoryProvider);
    expect(state.value?.currencySymbol, r'€');
    expect(await db.syncOutboxDao.pendingEntries('clearout'), isNotEmpty);
  });
}
