import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/local/mappers/item_mappers.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  test('itemFromLocalRow parses listedOn JSON into a list of maps', () async {
    final localId = await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout',
      name: 'Test',
      listedOn: Value(jsonEncode([
        {'platform': 'Vinted', 'url': '', 'date': '2026-01-01'},
      ])),
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));
    final row = (await db.itemsLocalDao.getByLocalId(localId))!;

    final item = itemFromLocalRow(row);

    expect(item.localId, localId);
    expect(item.name, 'Test');
    expect(item.listedOn.single['platform'], 'Vinted');
  });

  test('itemToLocalCompanion round-trips back through the DAO, listedOn re-encoded as JSON', () async {
    final localId = await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout',
      name: 'Original',
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));
    final original = itemFromLocalRow((await db.itemsLocalDao.getByLocalId(localId))!);
    final edited = original.copyWith(name: 'Edited', listedOn: [
      {'platform': 'eBay', 'url': 'https://x', 'date': '2026-02-01'},
    ]);

    await db.itemsLocalDao.updateItem(itemToLocalCompanion(edited));

    final reloaded = itemFromLocalRow((await db.itemsLocalDao.getByLocalId(localId))!);
    expect(reloaded.name, 'Edited');
    expect(reloaded.listedOn.single['platform'], 'eBay');
  });

  test('itemServerJsonToLocalCompanion maps a backend Item JSON to a local companion', () {
    final json = {
      'id': 42,
      'name': 'From Server',
      'primary_status': 'Sold',
      'sub_status': 'Paid',
      'listed_on': [
        {'platform': 'Vinted', 'url': '', 'date': '2026-01-01'},
      ],
      'sold_on': 'Vinted',
      'buyer_name': 'Alice',
      'cost_price': 5.0,
      'sale_price': 20.0,
      'fees': 1.0,
      'shipping_cost': 2.5,
      'shipping_method': 'Royal Mail',
      'packed': 1,
      'has_photos': 1,
      'tracking_ref': 'TRACK1',
      'return_tracking_ref': '',
      'return_shipping_method': '',
      'return_shipping_cost': 0,
      'source': 'Charity shop',
      'status_date': '',
      'paid_date': '2026-01-05',
      'pending_payment_date': '',
      'reduced_at': '',
      'reimbursed': 0,
      'reimbursed_amount': 0,
      'refund_amount': 0,
      'listing_title': 'Nice Widget',
      'listing_description': 'A widget',
      'archived': 0,
      'notes': '',
      'relisted_count': 0,
      'deleted_at': '',
      'created_at': '2026-01-01 00:00:00',
      'updated_at': '2026-01-05 00:00:00',
      'version': 3,
    };

    final companion = itemServerJsonToLocalCompanion(json, databaseName: 'clearout');

    expect(companion.serverId.value, 42);
    expect(companion.name.value, 'From Server');
    expect(companion.version.value, 3);
    expect(companion.syncStatus.value, 'synced');
    expect(jsonDecode(companion.listedOn.value).first['platform'], 'Vinted');
    expect(companion.packed.value, isTrue);
  });

  test('itemToServerFields only includes EDITABLE_ITEM_COLUMNS, snake_cased', () {
    final item = itemFromLocalRow(LocalItem(
      localId: 1,
      serverId: null,
      databaseName: 'clearout',
      version: 1,
      syncStatus: 'pending',
      name: 'Test',
      primaryStatus: 'List',
      subStatus: 'Draft',
      listedOn: '[]',
      soldOn: '',
      buyerName: '',
      costPrice: 0,
      salePrice: 0,
      fees: 0,
      shippingCost: 0,
      shippingMethod: '',
      packed: false,
      hasPhotos: false,
      trackingRef: '',
      returnTrackingRef: '',
      returnShippingMethod: '',
      returnShippingCost: 0,
      source: '',
      statusDate: '',
      paidDate: '',
      pendingPaymentDate: '',
      reducedAt: '',
      reimbursed: false,
      reimbursedAmount: 0,
      refundAmount: 0,
      listingTitle: '',
      listingDescription: '',
      archived: false,
      notes: '',
      relistedCount: 0,
      deletedAt: '',
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));

    final fields = itemToServerFields(item);

    expect(fields['name'], 'Test');
    expect(fields['primary_status'], 'List');
    expect(fields.containsKey('id'), isFalse);
    expect(fields.containsKey('version'), isFalse);
    expect(fields.containsKey('created_at'), isFalse);
    expect(fields.containsKey('database_name'), isFalse);
  });
}
