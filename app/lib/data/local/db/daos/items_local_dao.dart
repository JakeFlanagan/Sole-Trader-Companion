import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_items.dart';

part 'items_local_dao.g.dart';

@DriftAccessor(tables: [LocalItems])
class ItemsLocalDao extends DatabaseAccessor<AppDatabase> with _$ItemsLocalDaoMixin {
  ItemsLocalDao(super.attachedDatabase);

  Future<int> insertItem(LocalItemsCompanion item) => into(localItems).insert(item);

  Future<bool> updateItem(LocalItemsCompanion item) => update(localItems).replace(item);

  Future<LocalItem?> getByLocalId(int localId) {
    return (select(localItems)..where((t) => t.localId.equals(localId))).getSingleOrNull();
  }

  Future<LocalItem?> getByServerId(int serverId) {
    return (select(localItems)..where((t) => t.serverId.equals(serverId))).getSingleOrNull();
  }

  Future<List<LocalItem>> allForDatabase(String databaseName) {
    return (select(localItems)
          ..where((t) => t.databaseName.equals(databaseName) & t.deletedAt.equals('')))
        .get();
  }

  Stream<List<LocalItem>> watchAllForDatabase(String databaseName) {
    return (select(localItems)
          ..where((t) => t.databaseName.equals(databaseName) & t.deletedAt.equals('')))
        .watch();
  }
}
