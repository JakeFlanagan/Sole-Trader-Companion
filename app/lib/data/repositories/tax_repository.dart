import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/tax_report.dart';
import '../remote/api_client.dart';
import '../remote/tax_api.dart';
import 'databases_repository.dart';
import 'items_repository.dart' show appDatabaseProvider;

class TaxRange {
  const TaxRange({this.from, this.to});
  final String? from;
  final String? to;

  String get cacheKey => 'tax:${from ?? ''}:${to ?? ''}';
}

final taxApiProvider = Provider<TaxApi>((ref) => DioTaxApi(ref.watch(apiClientProvider)));

/// Same fetch-then-cache-fallback shape as [DashboardRepository], but keyed
/// per date range (see [TaxRange.cacheKey]) since the range is user-chosen
/// and re-fetched on every change (there's no watchable stream here - each
/// call to [load] is a fresh one-shot fetch, same as the old app's
/// `renderTax()` re-fetching on every date change).
class TaxRepository extends AsyncNotifier<TaxReport> {
  @override
  Future<TaxReport> build() => _fetch(const TaxRange());

  Future<TaxReport> _fetch(TaxRange range) async {
    final db = ref.read(appDatabaseProvider);
    // See DashboardRepository._fetch()'s comment - awaiting (not just
    // reading) the active database avoids racing this build() against
    // databasesRepositoryProvider's own still-in-flight fetch.
    final databaseName = (await ref.watch(databasesRepositoryProvider.future)).active ?? '';
    try {
      final json = await ref.read(taxApiProvider).getReport(from: range.from, to: range.to);
      final now = DateTime.now();
      await db.remoteCacheDao.put(databaseName, range.cacheKey, jsonEncode(json), now.toIso8601String());
      return TaxReport(raw: json, fetchedAt: now);
    } catch (_) {
      final cached = await db.remoteCacheDao.get(databaseName, range.cacheKey);
      if (cached == null) rethrow;
      return TaxReport(
        raw: jsonDecode(cached.payload) as Map<String, dynamic>,
        fetchedAt: DateTime.parse(cached.fetchedAt),
      );
    }
  }

  Future<void> load(TaxRange range) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(range));
  }

  Future<String> exportCsv(TaxRange range) {
    return ref.read(taxApiProvider).getCsv(from: range.from, to: range.to);
  }
}

final taxRepositoryProvider = AsyncNotifierProvider<TaxRepository, TaxReport>(TaxRepository.new);
