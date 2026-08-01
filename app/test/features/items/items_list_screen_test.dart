import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/remote/items_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart';
import 'package:stc_frontend_flutter/features/items/items_list_screen.dart';

import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../../data/sync/items_sync_test.dart' show FakeItemsApi;

Widget wrap(Widget child, {required AppDatabase db, required FakeItemsApi itemsApi, required FakeDatabasesApi databasesApi}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      itemsApiProvider.overrideWithValue(itemsApi),
      databasesApiProvider.overrideWithValue(databasesApi),
    ],
    child: MaterialApp(home: child),
  );
}

Future<int> _seedItem(
  AppDatabase db, {
  required String name,
  String primaryStatus = 'List',
  String subStatus = 'Draft',
  int? serverId,
  bool archived = false,
}) {
  return db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
    databaseName: 'clearout',
    name: name,
    primaryStatus: Value(primaryStatus),
    subStatus: Value(subStatus),
    serverId: Value(serverId),
    archived: Value(archived),
    createdAt: '2026-01-01 00:00:00',
    updatedAt: '2026-01-01 00:00:00',
  ));
}

void main() {
  late AppDatabase db;
  late FakeItemsApi itemsApi;
  late FakeDatabasesApi databasesApi;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    itemsApi = FakeItemsApi();
    databasesApi = FakeDatabasesApi()
      ..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
  });

  tearDown(() => db.close());

  testWidgets('shows the empty state when there are no items', (tester) async {
    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    expect(find.text('No items yet.'), findsOneWidget);
  });

  testWidgets('groups items under their primaryStatus pipeline section', (tester) async {
    await _seedItem(db, name: 'Vintage Lamp', primaryStatus: 'List', subStatus: 'Ready to list');
    await _seedItem(db, name: 'Old Radio', primaryStatus: 'Sold', subStatus: 'Awaiting payment');

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('items-section-List')), findsOneWidget);
    expect(find.byKey(const Key('items-section-Sold')), findsOneWidget);
    expect(find.text('Vintage Lamp'), findsOneWidget);
    expect(find.text('Ready to list'), findsOneWidget);
    expect(find.text('Old Radio'), findsOneWidget);
    expect(find.text('Awaiting payment'), findsOneWidget);
  });

  testWidgets('tapping quick-advance calls ItemsRepository.advanceItem and reflects the new subStatus', (tester) async {
    final localId = await _seedItem(db, name: 'Vintage Lamp', primaryStatus: 'List', subStatus: 'Draft', serverId: 501);
    itemsApi.nextUpdated = {
      'id': 501,
      'name': 'Vintage Lamp',
      'primary_status': 'List',
      'sub_status': 'Ready to list',
      'version': 2,
      'created_at': '2026-01-01 00:00:00',
      'updated_at': '2026-01-02 00:00:00',
    };

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('items-advance-$localId')));
    await tester.pumpAndSettle();

    expect(itemsApi.calls, contains('advance'));
    expect(find.text('Ready to list'), findsOneWidget);
    expect(find.text('Draft'), findsNothing);
  });

  testWidgets('a 409 missing_fields opens the dialog and retrying sends the filled-in fields', (tester) async {
    final localId = await _seedItem(db, name: 'Vintage Lamp', primaryStatus: 'List', subStatus: 'Ready to list', serverId: 501);
    itemsApi.nextError = const MissingFieldsException([
      {'field': 'tracking_ref', 'type': 'text', 'label': 'Tracking reference'},
    ]);
    itemsApi.failAdvanceOnce = true;
    itemsApi.nextUpdated = {
      'id': 501,
      'name': 'Vintage Lamp',
      'primary_status': 'Sold',
      'sub_status': 'Shipped',
      'version': 2,
      'created_at': '2026-01-01 00:00:00',
      'updated_at': '2026-01-02 00:00:00',
    };

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('items-advance-$localId')));
    await tester.pumpAndSettle();

    // the dialog opened, prompting for the missing field
    expect(find.byKey(const Key('missing-field-tracking_ref')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('missing-field-tracking_ref')), 'TRACK99');
    await tester.tap(find.byKey(const Key('missing-fields-submit-button')));
    await tester.pumpAndSettle();

    // advance was called twice: the initial attempt (no fields) that got
    // rejected, then the retry with the field the dialog collected.
    expect(itemsApi.calls.where((c) => c == 'advance').length, 2);
    expect(itemsApi.advanceFieldsArgs[0], isEmpty);
    expect(itemsApi.advanceFieldsArgs[1], {'tracking_ref': 'TRACK99'});

    // the retried call succeeded and the screen reflects the new state
    expect(find.text('Shipped'), findsOneWidget);
    expect(find.byKey(const Key('missing-field-tracking_ref')), findsNothing);
  });

  testWidgets('long-pressing an item enters selection mode and shows the bulk action bar', (tester) async {
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    final localId = await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout', name: 'Selectable', serverId: const Value(1),
      createdAt: '2026-01-01 00:00:00', updatedAt: '2026-01-01 00:00:00',
    ));
    final itemsApi = FakeItemsApi();
    final databasesApi = FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(Key('items-item-$localId')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('items-batch-mark-packed-button')), findsOneWidget);
    expect(find.byKey(Key('items-select-$localId')), findsOneWidget);
  });

  testWidgets('marking selected items packed calls batchUpdate with their serverIds, then clears selection', (tester) async {
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    final localId = await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout', name: 'To Pack', serverId: const Value(42),
      createdAt: '2026-01-01 00:00:00', updatedAt: '2026-01-01 00:00:00',
    ));
    final itemsApi = FakeItemsApi()..nextBatchCount = 1;
    final databasesApi = FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(Key('items-item-$localId')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('items-batch-mark-packed-button')));
    await tester.pumpAndSettle();

    expect(itemsApi.calls, contains('batchUpdate'));
    expect(itemsApi.lastBatchIds, [42]);
    expect(itemsApi.lastBatchUpdates, {'packed': true});
    expect(find.byKey(const Key('items-batch-mark-packed-button')), findsNothing);
  });

  testWidgets('tapping quick-advance on an item with no serverId shows a SnackBar instead of crashing', (tester) async {
    // No serverId, and inserted directly (not via ItemsRepository.createItem)
    // so there's no matching outbox entry either - the sync-on-open in
    // initState, and advanceItem's own internal syncNow() retry, both have
    // nothing to drain and the row stays unsynced, same as a genuinely
    // offline device.
    final localId = await _seedItem(db, name: 'Never Synced', primaryStatus: 'List', subStatus: 'Draft');

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('items-advance-$localId')));
    await tester.pumpAndSettle();

    expect(find.text("This item hasn't synced yet - check your connection and try again."), findsOneWidget);
    // The unresolvable-null-check TypeError this guards against would show
    // up as a FlutterError caught by the test framework; pumpAndSettle
    // above completing cleanly and the SnackBar text being found is the
    // "no uncaught exception" assertion.
  });

  testWidgets('opening the Inventory screen auto-syncs a pending outbox entry without any user action', (tester) async {
    final localId = await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout',
      name: 'Pending Create',
      syncStatus: const Value('pending'),
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));
    await db.syncOutboxDao.enqueue(SyncOutboxEntriesCompanion.insert(
      resourceType: 'item',
      localId: localId,
      opType: 'create',
      payload: '{"name":"Pending Create"}',
      createdAt: '2026-01-01 00:00:00',
    ));
    itemsApi.nextCreated = {'id': 900, 'name': 'Pending Create', 'version': 1};

    expect((await db.itemsLocalDao.getByLocalId(localId))!.syncStatus, 'pending');

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    final row = await db.itemsLocalDao.getByLocalId(localId);
    expect(row!.syncStatus, 'synced');
    expect(row.serverId, 900);
    expect(itemsApi.calls, contains('create'));
  });

  testWidgets('archived items are hidden by default and shown via the section menu toggle, scoped to that section only', (tester) async {
    await _seedItem(db, name: 'Active Item', primaryStatus: 'List', subStatus: 'Ready to list');
    await _seedItem(db, name: 'Old Archived Item', primaryStatus: 'List', subStatus: 'Ready to list', archived: true);
    await _seedItem(db, name: 'Old Sold Archived Item', primaryStatus: 'Sold', subStatus: 'Paid', archived: true);

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    expect(find.text('Active Item'), findsOneWidget);
    expect(find.text('Old Archived Item'), findsNothing);
    expect(find.text('Old Sold Archived Item'), findsNothing);
    expect(find.textContaining('Archive:'), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('items-section-menu-List')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('items-menu-toggle-archived-List')));
    await tester.pumpAndSettle();

    // Toggling List's archived items reveals only List's archived item -
    // Sold's stays hidden, since the setting is per-section, not global.
    expect(find.text('Old Archived Item'), findsOneWidget);
    expect(find.text('Old Sold Archived Item'), findsNothing);
    expect(find.textContaining('Archive:'), findsOneWidget);
  });

  testWidgets('all four pipeline sections render even when one has zero visible items, so its archived toggle stays reachable', (tester) async {
    await _seedItem(db, name: 'Only Return Item', primaryStatus: 'Return', subStatus: 'Returned', archived: true);

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    // List/Sold/Refund have no items at all, and Return's only item is
    // archived (so 0 visible) - all four sections must still render.
    expect(find.byKey(const Key('items-section-List')), findsOneWidget);
    expect(find.byKey(const Key('items-section-Sold')), findsOneWidget);
    expect(find.byKey(const Key('items-section-Return')), findsOneWidget);
    expect(find.byKey(const Key('items-section-Refund')), findsOneWidget);
    expect(find.text('Only Return Item'), findsNothing);
    expect(find.textContaining('Returns - 0 Items'), findsOneWidget);

    await tester.tap(find.byKey(const Key('items-section-menu-Return')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('items-menu-toggle-archived-Return')));
    await tester.pumpAndSettle();

    expect(find.text('Only Return Item'), findsOneWidget);
  });

  testWidgets('a zero-item section starts collapsed and stays that way until it has items', (tester) async {
    await _seedItem(db, name: 'Only Return Item', primaryStatus: 'Return', subStatus: 'Returned', archived: true);

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    // Return has 0 visible items, so its column-header row (and thus its
    // sort controls) shouldn't be present, and tapping the section header
    // shouldn't reveal it either - there's nothing to expand into.
    expect(find.byKey(const Key('items-sort-Return-name')), findsNothing);
    await tester.tap(find.byKey(const Key('items-section-Return')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('items-sort-Return-name')), findsNothing);

    // Revealing Return's one archived item via the (still-reachable)
    // overflow menu gives the section something to show, so it becomes
    // expandable again - and does so without needing another tap.
    await tester.tap(find.byKey(const Key('items-section-menu-Return')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('items-menu-toggle-archived-Return')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('items-sort-Return-name')), findsOneWidget);
    expect(find.text('Only Return Item'), findsOneWidget);
  });

  testWidgets('searching filters items by name across all sections, including archived ones', (tester) async {
    await _seedItem(db, name: 'Vintage Lamp', primaryStatus: 'List', subStatus: 'Ready to list');
    await _seedItem(db, name: 'Retro Radio', primaryStatus: 'Sold', subStatus: 'Paid', archived: true);

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('items-search-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('items-search-field')), 'radio');
    await tester.pumpAndSettle();

    expect(find.text('Vintage Lamp'), findsNothing);
    // Search looks past the default archived-hide filter too.
    expect(find.text('Retro Radio'), findsOneWidget);
  });

  testWidgets('a Sold section defaults to sorting by least-complete pipeline first', (tester) async {
    await _seedItem(db, name: 'Paid Item', primaryStatus: 'Sold', subStatus: 'Paid');
    await _seedItem(db, name: 'New Sale', primaryStatus: 'Sold', subStatus: 'Needs Shipping');
    await _seedItem(db, name: 'Mid Sale', primaryStatus: 'Sold', subStatus: 'Shipped');

    await tester.pumpWidget(wrap(const ItemsListScreen(), db: db, itemsApi: itemsApi, databasesApi: databasesApi));
    await tester.pumpAndSettle();

    final newSaleY = tester.getCenter(find.text('New Sale')).dy;
    final midSaleY = tester.getCenter(find.text('Mid Sale')).dy;
    final paidItemY = tester.getCenter(find.text('Paid Item')).dy;

    expect(newSaleY, lessThan(midSaleY));
    expect(midSaleY, lessThan(paidItemY));
  });
}
