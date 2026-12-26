import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_activity_log.dart';
import '../tables/local_price_history.dart';
import '../tables/local_sale_history.dart';

part 'item_history_local_dao.g.dart';

@DriftAccessor(tables: [LocalPriceHistory, LocalSaleHistory, LocalActivityLog])
class ItemHistoryLocalDao extends DatabaseAccessor<AppDatabase> with _$ItemHistoryLocalDaoMixin {
  ItemHistoryLocalDao(super.attachedDatabase);

  Future<int> insertPriceHistory(LocalPriceHistoryCompanion entry) => into(localPriceHistory).insert(entry);

  Future<List<LocalPriceHistoryData>> priceHistoryForItem(int itemLocalId) {
    return (select(localPriceHistory)
          ..where((t) => t.itemLocalId.equals(itemLocalId))
          ..orderBy([(t) => OrderingTerm.desc(t.id)]))
        .get();
  }

  Future<int> insertSaleHistory(LocalSaleHistoryCompanion entry) => into(localSaleHistory).insert(entry);

  Future<List<LocalSaleHistoryData>> saleHistoryForItem(int itemLocalId) {
    return (select(localSaleHistory)
          ..where((t) => t.itemLocalId.equals(itemLocalId))
          ..orderBy([(t) => OrderingTerm.desc(t.id)]))
        .get();
  }

  Future<int> insertActivityLog(LocalActivityLogCompanion entry) => into(localActivityLog).insert(entry);

  Future<List<LocalActivityLogData>> activityLogForItem(int itemLocalId) {
    return (select(localActivityLog)
          ..where((t) => t.itemLocalId.equals(itemLocalId))
          ..orderBy([(t) => OrderingTerm.desc(t.id)]))
        .get();
  }
}
