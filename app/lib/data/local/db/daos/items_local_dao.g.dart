// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_local_dao.dart';

// ignore_for_file: type=lint
mixin _$ItemsLocalDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalItemsTable get localItems => attachedDatabase.localItems;
  ItemsLocalDaoManager get managers => ItemsLocalDaoManager(this);
}

class ItemsLocalDaoManager {
  final _$ItemsLocalDaoMixin _db;
  ItemsLocalDaoManager(this._db);
  $$LocalItemsTableTableManager get localItems =>
      $$LocalItemsTableTableManager(_db.attachedDatabase, _db.localItems);
}
