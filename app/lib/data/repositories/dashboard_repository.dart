import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/dashboard_stats.dart';
import '../remote/api_client.dart';
import '../remote/stats_api.dart';
import 'databases_repository.dart';
import 'items_repository.dart' show appDatabaseProvider;

const _cacheKey = 'stats';

final statsApiProvider = Provider<StatsApi>((ref) => DioStatsApi(ref.watch(apiClientProvider)));

/// `GET /stats` has no local recomputation while offline (see the design
/// spec's "Out of scope") - this repository is just a fetch-then-cache
/// wrapper: [build] always tries the network first (so pull-to-refresh and
/// first load look the same), falling back to the last cached snapshot in
/// [RemoteCache] when that fails, still returned successfully (not as an
/// error) so the Dashboard screen can render it under an "offline" banner.
class DashboardRepository extends AsyncNotifier<DashboardStats> {
  @override
  Future<DashboardStats> build() => _fetch();

  Future<DashboardStats> _fetch() async {
    final db = ref.read(appDatabaseProvider);
    // Awaiting (not just reading) the active database - watching only
    // `.value` here would race build()'s very first run against
    // databasesRepositoryProvider's own still-in-flight fetch, silently
    // caching/reading under databaseName '' instead of the real one.
    final databaseName = (await ref.watch(databasesRepositoryProvider.future)).active ?? '';
    try {
      final json = await ref.read(statsApiProvider).getStats();
      final now = DateTime.now();
      await db.remoteCacheDao.put(databaseName, _cacheKey, jsonEncode(json), now.toIso8601String());
      return DashboardStats(raw: json, fetchedAt: now);
    } catch (_) {
      final cached = await db.remoteCacheDao.get(databaseName, _cacheKey);
      if (cached == null) rethrow;
      return DashboardStats(
        raw: jsonDecode(cached.payload) as Map<String, dynamic>,
        fetchedAt: DateTime.parse(cached.fetchedAt),
      );
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}

final dashboardRepositoryProvider = AsyncNotifierProvider<DashboardRepository, DashboardStats>(DashboardRepository.new);
