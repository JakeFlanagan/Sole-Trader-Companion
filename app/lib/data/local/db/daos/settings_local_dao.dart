import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_settings.dart';

part 'settings_local_dao.g.dart';

@DriftAccessor(tables: [LocalSettings])
class SettingsLocalDao extends DatabaseAccessor<AppDatabase> with _$SettingsLocalDaoMixin {
  SettingsLocalDao(super.attachedDatabase);

  Future<LocalSetting?> getForDatabase(String databaseName) {
    return (select(localSettings)..where((t) => t.databaseName.equals(databaseName))).getSingleOrNull();
  }

  Stream<LocalSetting?> watchForDatabase(String databaseName) {
    return (select(localSettings)..where((t) => t.databaseName.equals(databaseName))).watchSingleOrNull();
  }

  Future<void> upsert(LocalSettingsCompanion row) {
    return into(localSettings).insertOnConflictUpdate(row);
  }
}
