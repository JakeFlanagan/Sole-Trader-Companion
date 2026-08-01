/// Thrown by [ItemsRepository.advanceItem] when the item being advanced
/// still has no `serverId` after a best-effort sync attempt - i.e. it was
/// created locally but the create outbox entry hasn't reached the server
/// yet (most commonly: genuinely offline). Distinct from the null-check
/// `TypeError` that used to leak out of `advanceItem` in this situation, so
/// callers can catch it and show a clear, actionable message instead of an
/// uncaught crash.
class ItemNotSyncedException implements Exception {}

class Item {
  const Item({
    required this.localId,
    required this.serverId,
    required this.databaseName,
    required this.version,
    required this.syncStatus,
    required this.name,
    required this.primaryStatus,
    required this.subStatus,
    required this.listedOn,
    required this.soldOn,
    required this.buyerName,
    required this.costPrice,
    required this.salePrice,
    required this.fees,
    required this.shippingCost,
    required this.shippingMethod,
    required this.packed,
    required this.hasPhotos,
    required this.trackingRef,
    required this.returnTrackingRef,
    required this.returnShippingMethod,
    required this.returnShippingCost,
    required this.source,
    required this.statusDate,
    required this.paidDate,
    required this.pendingPaymentDate,
    required this.reducedAt,
    required this.reimbursed,
    required this.reimbursedAmount,
    required this.refundAmount,
    required this.listingTitle,
    required this.listingDescription,
    required this.archived,
    required this.notes,
    required this.relistedCount,
    required this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final int localId;
  final int? serverId;
  final String databaseName;
  final int version;
  final String syncStatus;

  final String name;
  final String primaryStatus;
  final String subStatus;
  final List<Map<String, dynamic>> listedOn;
  final String soldOn;
  final String buyerName;
  final double costPrice;
  final double salePrice;
  final double fees;
  final double shippingCost;
  final String shippingMethod;
  final bool packed;
  final bool hasPhotos;
  final String trackingRef;
  final String returnTrackingRef;
  final String returnShippingMethod;
  final double returnShippingCost;
  final String source;
  final String statusDate;
  final String paidDate;
  final String pendingPaymentDate;
  final String reducedAt;
  final bool reimbursed;
  final double reimbursedAmount;
  final double refundAmount;
  final String listingTitle;
  final String listingDescription;
  final bool archived;
  final String notes;
  final int relistedCount;
  final String deletedAt;
  final String createdAt;
  final String updatedAt;

  /// Intentionally covers only the fields the Item Editor screen's first
  /// pass edits directly (see the Items feature plan's Task 6). Fields
  /// like `listingTitle`/`listingDescription`/`archived` ARE editable on
  /// the backend and ARE required for some status transitions, but aren't
  /// exposed here yet - extend this list rather than working around its
  /// absence when a screen needs to set one of the omitted fields.
  Item copyWith({
    String? name,
    String? primaryStatus,
    String? subStatus,
    List<Map<String, dynamic>>? listedOn,
    String? soldOn,
    String? buyerName,
    double? costPrice,
    double? salePrice,
    double? fees,
    double? shippingCost,
    String? shippingMethod,
    bool? packed,
    bool? hasPhotos,
    String? trackingRef,
    String? returnTrackingRef,
    String? returnShippingMethod,
    double? returnShippingCost,
    String? source,
    String? statusDate,
    String? paidDate,
    String? notes,
  }) {
    return Item(
      localId: localId,
      serverId: serverId,
      databaseName: databaseName,
      version: version,
      syncStatus: syncStatus,
      name: name ?? this.name,
      primaryStatus: primaryStatus ?? this.primaryStatus,
      subStatus: subStatus ?? this.subStatus,
      listedOn: listedOn ?? this.listedOn,
      soldOn: soldOn ?? this.soldOn,
      buyerName: buyerName ?? this.buyerName,
      costPrice: costPrice ?? this.costPrice,
      salePrice: salePrice ?? this.salePrice,
      fees: fees ?? this.fees,
      shippingCost: shippingCost ?? this.shippingCost,
      shippingMethod: shippingMethod ?? this.shippingMethod,
      packed: packed ?? this.packed,
      hasPhotos: hasPhotos ?? this.hasPhotos,
      trackingRef: trackingRef ?? this.trackingRef,
      returnTrackingRef: returnTrackingRef ?? this.returnTrackingRef,
      returnShippingMethod: returnShippingMethod ?? this.returnShippingMethod,
      returnShippingCost: returnShippingCost ?? this.returnShippingCost,
      source: source ?? this.source,
      statusDate: statusDate ?? this.statusDate,
      paidDate: paidDate ?? this.paidDate,
      pendingPaymentDate: pendingPaymentDate,
      reducedAt: reducedAt,
      reimbursed: reimbursed,
      reimbursedAmount: reimbursedAmount,
      refundAmount: refundAmount,
      listingTitle: listingTitle,
      listingDescription: listingDescription,
      archived: archived,
      notes: notes ?? this.notes,
      relistedCount: relistedCount,
      deletedAt: deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// What it sold for, minus what it cost, fees, shipping, and return
  /// shipping - mirrors `profit()` in `stc-old-frontend/static/js/format.js`.
  double get profit => salePrice - costPrice - fees - shippingCost - returnShippingCost;
}
