import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/remote/tax_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/tax_repository.dart';

import 'databases_repository_test.dart' show FakeDatabasesApi;

class FakeTaxApi implements TaxApi {
  Map<String, dynamic>? nextReport;
  String nextCsv = '';
  Object? nextError;
  final List<String> calls = [];

  @override
  Future<Map<String, dynamic>> getReport({String? from, String? to}) async {
    calls.add('getReport');
    if (nextError != null) throw nextError!;
    return nextReport!;
  }

  @override
  Future<String> getCsv({String? from, String? to}) async {
    calls.add('getCsv');
    return nextCsv;
  }
}

void main() {
  late AppDatabase db;
  late FakeTaxApi taxApi;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    taxApi = FakeTaxApi();
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      taxApiProvider.overrideWithValue(taxApi),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ]);
  });

  tearDown(() {
    container.dispose();
    return db.close();
  });

  test('build() fetches the all-time report by default', () async {
    taxApi.nextReport = {
      'totals': {'revenue': 200},
      'items': [],
      'expenses': [],
      'unaccounted': [],
      'quarterly_trend': [],
    };

    final report = await container.read(taxRepositoryProvider.future);

    expect(report.totals['revenue'], 200);
  });

  test('load() re-fetches for a specific date range and caches it under its own key', () async {
    taxApi.nextReport = {'totals': {'revenue': 0}, 'items': [], 'expenses': [], 'unaccounted': [], 'quarterly_trend': []};
    await container.read(taxRepositoryProvider.future);

    taxApi.nextReport = {'totals': {'revenue': 500}, 'items': [], 'expenses': [], 'unaccounted': [], 'quarterly_trend': []};
    await container.read(taxRepositoryProvider.notifier).load(const TaxRange(from: '2026-01-01', to: '2026-03-31'));

    final state = container.read(taxRepositoryProvider);
    expect(state.value?.totals['revenue'], 500);
    final cached = await db.remoteCacheDao.get('clearout', 'tax:2026-01-01:2026-03-31');
    expect(cached, isNotNull);
  });

  test('exportCsv delegates to TaxApi.getCsv', () async {
    taxApi.nextCsv = 'name,amount\nWidget,9.99\n';

    final csv = await container.read(taxRepositoryProvider.notifier).exportCsv(const TaxRange());

    expect(csv, contains('Widget'));
    expect(taxApi.calls, contains('getCsv'));
  });
}
