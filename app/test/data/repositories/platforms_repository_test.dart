import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/remote/platforms_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/platforms_repository.dart';

import 'databases_repository_test.dart' show FakeDatabasesApi;

class FakePlatformsApi implements PlatformsApi {
  List<Map<String, dynamic>> nextList = const [];
  Object? nextError;

  @override
  Future<List<Map<String, dynamic>>> list() async {
    if (nextError != null) throw nextError!;
    return nextList;
  }
}

void main() {
  late AppDatabase db;
  late FakePlatformsApi platformsApi;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    platformsApi = FakePlatformsApi();
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      platformsApiProvider.overrideWithValue(platformsApi),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ]);
  });

  tearDown(() {
    container.dispose();
    return db.close();
  });

  test('build() fetches from the API and maps rows to PlatformStat', () async {
    platformsApi.nextList = [
      {'platform': 'Vinted', 'revenue': 50.0, 'profit': 40.0, 'sold_count': 3},
    ];

    final snapshot = await container.read(platformsRepositoryProvider.future);

    expect(snapshot.platforms.single.platform, 'Vinted');
    expect(snapshot.platforms.single.revenue, 50.0);
  });

  test('build() falls back to the cached snapshot on fetch failure', () async {
    platformsApi.nextList = [
      {'platform': 'eBay', 'revenue': 20.0, 'profit': 10.0, 'sold_count': 1},
    ];
    await container.read(platformsRepositoryProvider.future);

    platformsApi.nextError = Exception('offline');
    await container.read(platformsRepositoryProvider.notifier).refresh();

    final state = container.read(platformsRepositoryProvider);
    expect(state.value?.platforms.single.platform, 'eBay');
  });
}
