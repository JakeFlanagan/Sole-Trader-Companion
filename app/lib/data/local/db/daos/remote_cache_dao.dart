import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/remote_cache.dart';

part 'remote_cache_dao.g.dart';

@DriftAccessor(tables: [RemoteCache])
class RemoteCacheDao extends DatabaseAccessor<AppDatabase> with _$RemoteCacheDaoMixin {
  RemoteCacheDao(super.attachedDatabase);

  Future<RemoteCacheData?> get(String databaseName, String cacheKey) {
    return (select(remoteCache)
          ..where((t) => t.databaseName.equals(databaseName) & t.cacheKey.equals(cacheKey)))
        .getSingleOrNull();
  }

  Future<void> put(String databaseName, String cacheKey, String payload, String fetchedAt) {
    return into(remoteCache).insertOnConflictUpdate(RemoteCacheCompanion.insert(
      databaseName: databaseName,
      cacheKey: cacheKey,
      payload: payload,
      fetchedAt: fetchedAt,
    ));
  }
}
