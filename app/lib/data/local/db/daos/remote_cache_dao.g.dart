// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remote_cache_dao.dart';

// ignore_for_file: type=lint
mixin _$RemoteCacheDaoMixin on DatabaseAccessor<AppDatabase> {
  $RemoteCacheTable get remoteCache => attachedDatabase.remoteCache;
  RemoteCacheDaoManager get managers => RemoteCacheDaoManager(this);
}

class RemoteCacheDaoManager {
  final _$RemoteCacheDaoMixin _db;
  RemoteCacheDaoManager(this._db);
  $$RemoteCacheTableTableManager get remoteCache =>
      $$RemoteCacheTableTableManager(_db.attachedDatabase, _db.remoteCache);
}
