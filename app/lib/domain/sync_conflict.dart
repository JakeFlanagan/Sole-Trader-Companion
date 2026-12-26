class SyncConflictItem {
  const SyncConflictItem({
    required this.id,
    required this.resourceType,
    required this.localId,
    required this.localPayload,
    required this.serverPayload,
    required this.serverVersion,
    required this.detectedAt,
  });

  final int id;
  final String resourceType;
  final int localId;
  final Map<String, dynamic> localPayload;
  final Map<String, dynamic> serverPayload;
  final int serverVersion;
  final String detectedAt;

  /// Field names present on either side that differ - what the
  /// field-by-field resolution UI iterates over.
  Set<String> get differingFields {
    final keys = {...localPayload.keys, ...serverPayload.keys};
    return keys.where((k) => localPayload[k] != serverPayload[k]).toSet();
  }
}
