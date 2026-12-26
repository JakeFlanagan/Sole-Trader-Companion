import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../domain/item.dart';
import '../db/app_database.dart';

Item itemFromLocalRow(LocalItem row) {
  return Item(
    localId: row.localId,
    serverId: row.serverId,
    databaseName: row.databaseName,
    version: row.version,
    syncStatus: row.syncStatus,
    name: row.name,
    primaryStatus: row.primaryStatus,
    subStatus: row.subStatus,
    listedOn: (jsonDecode(row.listedOn) as List).map((e) => (e as Map).cast<String, dynamic>()).toList(),
    soldOn: row.soldOn,
    buyerName: row.buyerName,
    costPrice: row.costPrice,
    salePrice: row.salePrice,
    fees: row.fees,
    shippingCost: row.shippingCost,
    shippingMethod: row.shippingMethod,
    packed: row.packed,
    hasPhotos: row.hasPhotos,
    trackingRef: row.trackingRef,
    returnTrackingRef: row.returnTrackingRef,
    returnShippingMethod: row.returnShippingMethod,
    returnShippingCost: row.returnShippingCost,
    source: row.source,
    statusDate: row.statusDate,
    paidDate: row.paidDate,
    pendingPaymentDate: row.pendingPaymentDate,
    reducedAt: row.reducedAt,
    reimbursed: row.reimbursed,
    reimbursedAmount: row.reimbursedAmount,
    refundAmount: row.refundAmount,
    listingTitle: row.listingTitle,
    listingDescription: row.listingDescription,
    archived: row.archived,
    notes: row.notes,
    relistedCount: row.relistedCount,
    deletedAt: row.deletedAt,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

LocalItemsCompanion itemToLocalCompanion(Item item) {
  return LocalItemsCompanion(
    localId: Value(item.localId),
    serverId: Value(item.serverId),
    databaseName: Value(item.databaseName),
    version: Value(item.version),
    syncStatus: Value(item.syncStatus),
    name: Value(item.name),
    primaryStatus: Value(item.primaryStatus),
    subStatus: Value(item.subStatus),
    listedOn: Value(jsonEncode(item.listedOn)),
    soldOn: Value(item.soldOn),
    buyerName: Value(item.buyerName),
    costPrice: Value(item.costPrice),
    salePrice: Value(item.salePrice),
    fees: Value(item.fees),
    shippingCost: Value(item.shippingCost),
    shippingMethod: Value(item.shippingMethod),
    packed: Value(item.packed),
    hasPhotos: Value(item.hasPhotos),
    trackingRef: Value(item.trackingRef),
    returnTrackingRef: Value(item.returnTrackingRef),
    returnShippingMethod: Value(item.returnShippingMethod),
    returnShippingCost: Value(item.returnShippingCost),
    source: Value(item.source),
    statusDate: Value(item.statusDate),
    paidDate: Value(item.paidDate),
    pendingPaymentDate: Value(item.pendingPaymentDate),
    reducedAt: Value(item.reducedAt),
    reimbursed: Value(item.reimbursed),
    reimbursedAmount: Value(item.reimbursedAmount),
    refundAmount: Value(item.refundAmount),
    listingTitle: Value(item.listingTitle),
    listingDescription: Value(item.listingDescription),
    archived: Value(item.archived),
    notes: Value(item.notes),
    relistedCount: Value(item.relistedCount),
    deletedAt: Value(item.deletedAt),
    createdAt: Value(item.createdAt),
    updatedAt: Value(item.updatedAt),
  );
}

LocalItemsCompanion itemServerJsonToLocalCompanion(
  Map<String, dynamic> json, {
  required String databaseName,
  int? localId,
}) {
  return LocalItemsCompanion(
    localId: localId == null ? const Value.absent() : Value(localId),
    serverId: Value(json['id'] as int),
    databaseName: Value(databaseName),
    version: Value(json['version'] as int),
    syncStatus: const Value('synced'),
    name: Value(json['name'] as String? ?? ''),
    primaryStatus: Value(json['primary_status'] as String? ?? 'List'),
    subStatus: Value(json['sub_status'] as String? ?? 'Draft'),
    listedOn: Value(jsonEncode(json['listed_on'] ?? [])),
    soldOn: Value(json['sold_on'] as String? ?? ''),
    buyerName: Value(json['buyer_name'] as String? ?? ''),
    costPrice: Value((json['cost_price'] as num?)?.toDouble() ?? 0),
    salePrice: Value((json['sale_price'] as num?)?.toDouble() ?? 0),
    fees: Value((json['fees'] as num?)?.toDouble() ?? 0),
    shippingCost: Value((json['shipping_cost'] as num?)?.toDouble() ?? 0),
    shippingMethod: Value(json['shipping_method'] as String? ?? ''),
    packed: Value((json['packed'] as num? ?? 0) != 0),
    hasPhotos: Value((json['has_photos'] as num? ?? 0) != 0),
    trackingRef: Value(json['tracking_ref'] as String? ?? ''),
    returnTrackingRef: Value(json['return_tracking_ref'] as String? ?? ''),
    returnShippingMethod: Value(json['return_shipping_method'] as String? ?? ''),
    returnShippingCost: Value((json['return_shipping_cost'] as num?)?.toDouble() ?? 0),
    source: Value(json['source'] as String? ?? ''),
    statusDate: Value(json['status_date'] as String? ?? ''),
    paidDate: Value(json['paid_date'] as String? ?? ''),
    pendingPaymentDate: Value(json['pending_payment_date'] as String? ?? ''),
    reducedAt: Value(json['reduced_at'] as String? ?? ''),
    reimbursed: Value((json['reimbursed'] as num? ?? 0) != 0),
    reimbursedAmount: Value((json['reimbursed_amount'] as num?)?.toDouble() ?? 0),
    refundAmount: Value((json['refund_amount'] as num?)?.toDouble() ?? 0),
    listingTitle: Value(json['listing_title'] as String? ?? ''),
    listingDescription: Value(json['listing_description'] as String? ?? ''),
    archived: Value((json['archived'] as num? ?? 0) != 0),
    notes: Value(json['notes'] as String? ?? ''),
    relistedCount: Value((json['relisted_count'] as num?)?.toInt() ?? 0),
    deletedAt: Value(json['deleted_at'] as String? ?? ''),
    createdAt: Value(json['created_at'] as String),
    updatedAt: Value(json['updated_at'] as String),
  );
}

const _editableColumns = {
  'name', 'primary_status', 'sub_status', 'listed_on', 'sold_on',
  'buyer_name', 'cost_price', 'sale_price', 'fees', 'shipping_cost',
  'shipping_method', 'packed', 'has_photos', 'tracking_ref',
  'return_tracking_ref', 'return_shipping_method', 'source', 'status_date',
  'paid_date', 'pending_payment_date', 'reduced_at', 'reimbursed', 'reimbursed_amount',
  'refund_amount', 'return_shipping_cost', 'listing_title', 'listing_description', 'archived',
  'notes', 'relisted_count',
};

/// Applies a partial server-style updates map (snake_case keys, the same
/// shape sent to `ItemsApi.batchUpdate`) onto an existing [LocalItem] row,
/// for optimistic local reconciliation right after a successful batch API
/// call - see `ItemsRepository.batchUpdate`, which doesn't get item bodies
/// back from the batch endpoint (only `{ok, count}`) and would otherwise
/// leave local rows stale until some future full pull.
///
/// Reuses [itemServerJsonToLocalCompanion]'s snake_case-to-column mapping
/// instead of duplicating that whole table: builds a full snake_case json
/// representation of the row's *current* values (via [itemToServerFields]),
/// overlays `updates` on top, feeds the merged map through the existing
/// mapper, then restores the row's own `syncStatus`. A batch update doesn't
/// go through the outbox, so it shouldn't stomp on an unrelated pending
/// local edit by force-marking the row 'synced'.
///
/// Booleans need normalizing before that hand-off: [itemToServerFields] (and
/// any caller-supplied `updates`, e.g. `{'packed': true}`) use Dart's native
/// `bool`, but [itemServerJsonToLocalCompanion] mirrors the *server's* JSON
/// convention for boolean columns (`packed`/`has_photos`/`reimbursed`/
/// `archived`), which comes back as a numeric `0`/`1`, not `true`/`false` -
/// hence the blanket `bool -> 1/0` pass below rather than duplicating the
/// four-column list here too.
LocalItemsCompanion applyBatchUpdateToLocalRow(
  LocalItem row,
  Map<String, dynamic> updates, {
  required String databaseName,
}) {
  final merged = <String, dynamic>{
    ...itemToServerFields(itemFromLocalRow(row)),
    ...updates,
    'id': row.serverId,
    'version': row.version,
    'created_at': row.createdAt,
    'updated_at': row.updatedAt,
  }.map((key, value) => MapEntry(key, value is bool ? (value ? 1 : 0) : value));
  final companion = itemServerJsonToLocalCompanion(merged, databaseName: databaseName, localId: row.localId);
  return companion.copyWith(syncStatus: Value(row.syncStatus));
}

Map<String, dynamic> itemToServerFields(Item item) {
  final full = <String, dynamic>{
    'name': item.name,
    'primary_status': item.primaryStatus,
    'sub_status': item.subStatus,
    'listed_on': item.listedOn,
    'sold_on': item.soldOn,
    'buyer_name': item.buyerName,
    'cost_price': item.costPrice,
    'sale_price': item.salePrice,
    'fees': item.fees,
    'shipping_cost': item.shippingCost,
    'shipping_method': item.shippingMethod,
    'packed': item.packed,
    'has_photos': item.hasPhotos,
    'tracking_ref': item.trackingRef,
    'return_tracking_ref': item.returnTrackingRef,
    'return_shipping_method': item.returnShippingMethod,
    'source': item.source,
    'status_date': item.statusDate,
    'paid_date': item.paidDate,
    'pending_payment_date': item.pendingPaymentDate,
    'reduced_at': item.reducedAt,
    'reimbursed': item.reimbursed,
    'reimbursed_amount': item.reimbursedAmount,
    'refund_amount': item.refundAmount,
    'return_shipping_cost': item.returnShippingCost,
    'listing_title': item.listingTitle,
    'listing_description': item.listingDescription,
    'archived': item.archived,
    'notes': item.notes,
    'relisted_count': item.relistedCount,
  };
  full.removeWhere((key, _) => !_editableColumns.contains(key));
  return full;
}
