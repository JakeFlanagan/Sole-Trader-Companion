// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_history_local_dao.dart';

// ignore_for_file: type=lint
mixin _$ItemHistoryLocalDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalPriceHistoryTable get localPriceHistory =>
      attachedDatabase.localPriceHistory;
  $LocalSaleHistoryTable get localSaleHistory =>
      attachedDatabase.localSaleHistory;
  $LocalActivityLogTable get localActivityLog =>
      attachedDatabase.localActivityLog;
  ItemHistoryLocalDaoManager get managers => ItemHistoryLocalDaoManager(this);
}

class ItemHistoryLocalDaoManager {
  final _$ItemHistoryLocalDaoMixin _db;
  ItemHistoryLocalDaoManager(this._db);
  $$LocalPriceHistoryTableTableManager get localPriceHistory =>
      $$LocalPriceHistoryTableTableManager(
        _db.attachedDatabase,
        _db.localPriceHistory,
      );
  $$LocalSaleHistoryTableTableManager get localSaleHistory =>
      $$LocalSaleHistoryTableTableManager(
        _db.attachedDatabase,
        _db.localSaleHistory,
      );
  $$LocalActivityLogTableTableManager get localActivityLog =>
      $$LocalActivityLogTableTableManager(
        _db.attachedDatabase,
        _db.localActivityLog,
      );
}
