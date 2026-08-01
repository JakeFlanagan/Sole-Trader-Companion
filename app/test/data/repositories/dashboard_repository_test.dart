import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/stats_api.dart';
import 'package:stc_frontend_flutter/data/repositories/dashboard_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';

import 'databases_repository_test.dart' show FakeDatabasesApi;

class FakeStatsApi implements StatsApi {
  Map<String, dynamic>? nextStats;
  Object? nextError;

  @override
  Future<Map<String, dynamic>> getStats() async {
    if (nextError != null) throw nextError!;
    return nextStats!;
  }
}

void main() {
  late AppDatabase db;
  late FakeStatsApi statsApi;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    statsApi = FakeStatsApi();
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      statsApiProvider.overrideWithValue(statsApi),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ]);
  });

  tearDown(() {
    container.dispose();
    return db.close();
  });

  test('build() fetches from the API and caches the snapshot', () async {
    statsApi.nextStats = {'total_items': 5, 'paid_total': 100};

    final stats = await container.read(dashboardRepositoryProvider.future);

    expect(stats.totalItems, 5);
    expect(stats.paidTotal, 100);
    final cached = await db.remoteCacheDao.get('clearout', 'stats');
    expect(cached, isNotNull);
  });

  test('build() falls back to the cached snapshot when the fetch fails', () async {
    statsApi.nextStats = {'total_items': 5, 'paid_total': 100};
    await container.read(dashboardRepositoryProvider.future);

    // Force a fresh repository instance to refetch from scratch on error.
    statsApi.nextError = Exception('offline');
    await container.read(dashboardRepositoryProvider.notifier).refresh();

    final state = container.read(dashboardRepositoryProvider);
    expect(state.value?.totalItems, 5);
  });
}
