import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/platform_stat.dart';
import '../remote/api_client.dart';
import '../remote/platforms_api.dart';
import 'databases_repository.dart';
import 'items_repository.dart' show appDatabaseProvider;

const _cacheKey = 'platforms';

final platformsApiProvider = Provider<PlatformsApi>((ref) => DioPlatformsApi(ref.watch(apiClientProvider)));

class PlatformsSnapshot {
  const PlatformsSnapshot({required this.platforms, required this.fetchedAt});
  final List<PlatformStat> platforms;
  final DateTime fetchedAt;
}

/// Same fetch-then-cache-fallback shape as [DashboardRepository] - see its
/// docstring for why.
class PlatformsRepository extends AsyncNotifier<PlatformsSnapshot> {
  @override
  Future<PlatformsSnapshot> build() => _fetch();

  Future<PlatformsSnapshot> _fetch() async {
    final db = ref.read(appDatabaseProvider);
    // See DashboardRepository._fetch()'s comment - awaiting (not just
    // reading) the active database avoids racing this build() against
    // databasesRepositoryProvider's own still-in-flight fetch.
    final databaseName = (await ref.watch(databasesRepositoryProvider.future)).active ?? '';
    try {
      final json = await ref.read(platformsApiProvider).list();
      final now = DateTime.now();
      await db.remoteCacheDao.put(databaseName, _cacheKey, jsonEncode(json), now.toIso8601String());
      return PlatformsSnapshot(platforms: json.map(PlatformStat.fromJson).toList(), fetchedAt: now);
    } catch (_) {
      final cached = await db.remoteCacheDao.get(databaseName, _cacheKey);
      if (cached == null) rethrow;
      final list = (jsonDecode(cached.payload) as List).cast<Map<String, dynamic>>();
      return PlatformsSnapshot(
        platforms: list.map(PlatformStat.fromJson).toList(),
        fetchedAt: DateTime.parse(cached.fetchedAt),
      );
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}

final platformsRepositoryProvider =
    AsyncNotifierProvider<PlatformsRepository, PlatformsSnapshot>(PlatformsRepository.new);
