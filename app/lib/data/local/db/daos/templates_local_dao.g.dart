// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'templates_local_dao.dart';

// ignore_for_file: type=lint
mixin _$TemplatesLocalDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalTemplatesTable get localTemplates => attachedDatabase.localTemplates;
  TemplatesLocalDaoManager get managers => TemplatesLocalDaoManager(this);
}

class TemplatesLocalDaoManager {
  final _$TemplatesLocalDaoMixin _db;
  TemplatesLocalDaoManager(this._db);
  $$LocalTemplatesTableTableManager get localTemplates =>
      $$LocalTemplatesTableTableManager(
        _db.attachedDatabase,
        _db.localTemplates,
      );
}
