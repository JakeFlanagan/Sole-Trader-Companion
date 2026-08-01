/// Named `ListingTemplate` (not `Template`) to avoid clashing with Flutter's
/// own `Template`-adjacent widget vocabulary and to match what this actually
/// is: a reusable listing-description snippet (see API.md's Templates
/// section), not a UI template.
class ListingTemplate {
  const ListingTemplate({
    required this.localId,
    required this.serverId,
    required this.databaseName,
    required this.version,
    required this.syncStatus,
    required this.category,
    required this.text,
    required this.deletedAt,
    required this.createdAt,
  });

  final int localId;
  final int? serverId;
  final String databaseName;
  final int version;
  final String syncStatus;

  final String category;
  final String text;
  final String deletedAt;
  final String createdAt;

  ListingTemplate copyWith({String? category, String? text}) {
    return ListingTemplate(
      localId: localId,
      serverId: serverId,
      databaseName: databaseName,
      version: version,
      syncStatus: syncStatus,
      category: category ?? this.category,
      text: text ?? this.text,
      deletedAt: deletedAt,
      createdAt: createdAt,
    );
  }
}
