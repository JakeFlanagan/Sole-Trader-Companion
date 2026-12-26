// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_local_dao.dart';

// ignore_for_file: type=lint
mixin _$SettingsLocalDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalSettingsTable get localSettings => attachedDatabase.localSettings;
  SettingsLocalDaoManager get managers => SettingsLocalDaoManager(this);
}

class SettingsLocalDaoManager {
  final _$SettingsLocalDaoMixin _db;
  SettingsLocalDaoManager(this._db);
  $$LocalSettingsTableTableManager get localSettings =>
      $$LocalSettingsTableTableManager(_db.attachedDatabase, _db.localSettings);
}
