import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_templates.dart';

part 'templates_local_dao.g.dart';

@DriftAccessor(tables: [LocalTemplates])
class TemplatesLocalDao extends DatabaseAccessor<AppDatabase> with _$TemplatesLocalDaoMixin {
  TemplatesLocalDao(super.attachedDatabase);

  Future<int> insertTemplate(LocalTemplatesCompanion template) => into(localTemplates).insert(template);

  Future<bool> updateTemplate(LocalTemplatesCompanion template) => update(localTemplates).replace(template);

  Future<LocalTemplate?> getByLocalId(int localId) {
    return (select(localTemplates)..where((t) => t.localId.equals(localId))).getSingleOrNull();
  }

  Future<LocalTemplate?> getByServerId(int serverId) {
    return (select(localTemplates)..where((t) => t.serverId.equals(serverId))).getSingleOrNull();
  }

  Future<List<LocalTemplate>> allForDatabase(String databaseName) {
    return (select(localTemplates)
          ..where((t) => t.databaseName.equals(databaseName) & t.deletedAt.equals(''))
          ..orderBy([(t) => OrderingTerm.asc(t.category), (t) => OrderingTerm.asc(t.localId)]))
        .get();
  }

  Stream<List<LocalTemplate>> watchAllForDatabase(String databaseName) {
    return (select(localTemplates)
          ..where((t) => t.databaseName.equals(databaseName) & t.deletedAt.equals(''))
          ..orderBy([(t) => OrderingTerm.asc(t.category), (t) => OrderingTerm.asc(t.localId)]))
        .watch();
  }
}
