import 'package:drift/drift.dart';

import '../../../domain/listing_template.dart';
import '../db/app_database.dart';

ListingTemplate templateFromLocalRow(LocalTemplate row) {
  return ListingTemplate(
    localId: row.localId,
    serverId: row.serverId,
    databaseName: row.databaseName,
    version: row.version,
    syncStatus: row.syncStatus,
    category: row.category,
    text: row.templateText,
    deletedAt: row.deletedAt,
    createdAt: row.createdAt,
  );
}

LocalTemplatesCompanion templateToLocalCompanion(ListingTemplate template) {
  return LocalTemplatesCompanion(
    localId: Value(template.localId),
    serverId: Value(template.serverId),
    databaseName: Value(template.databaseName),
    version: Value(template.version),
    syncStatus: Value(template.syncStatus),
    category: Value(template.category),
    templateText: Value(template.text),
    deletedAt: Value(template.deletedAt),
    createdAt: Value(template.createdAt),
  );
}

LocalTemplatesCompanion templateServerJsonToLocalCompanion(
  Map<String, dynamic> json, {
  required String databaseName,
  int? localId,
}) {
  return LocalTemplatesCompanion(
    localId: localId == null ? const Value.absent() : Value(localId),
    serverId: Value(json['id'] as int),
    databaseName: Value(databaseName),
    version: Value((json['version'] as num?)?.toInt() ?? 1),
    syncStatus: const Value('synced'),
    category: Value(json['category'] as String? ?? ''),
    templateText: Value(json['text'] as String? ?? ''),
    deletedAt: const Value(''),
    createdAt: Value(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
  );
}

Map<String, dynamic> templateToServerFields(ListingTemplate template) {
  return {'category': template.category, 'text': template.text};
}
