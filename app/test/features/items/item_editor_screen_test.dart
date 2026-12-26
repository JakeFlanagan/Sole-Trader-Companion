import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/settings_repository.dart';
import 'package:stc_frontend_flutter/features/items/item_editor_screen.dart';

import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../../data/repositories/settings_repository_test.dart' show FakeSettingsApi;
import '../../data/sync/items_sync_test.dart' show FakeItemsApi;

// The editor now also reads settingsRepositoryProvider (for the Listed-on
// platform choices) - without overriding settingsApiProvider, that repository
// reaches for a real Dio call whose AuthInterceptor reads flutter_secure_
// storage over a real platform channel. This widget-test environment has no
// handler for that channel and (like Clipboard.setData - see tax_screen_test)
// the resulting Future never resolves at all, leaving the editor's own
// _loading spinner stuck forever and pumpAndSettle() timing out.
Widget wrap(Widget child, {required AppDatabase db}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      itemsApiProvider.overrideWithValue(FakeItemsApi()),
      settingsApiProvider.overrideWithValue(FakeSettingsApi()),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  testWidgets('create mode: filling the name and saving creates a new local item', (tester) async {
    await tester.pumpWidget(wrap(const ItemEditorScreen(localId: null), db: db));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('item-editor-name-field')), 'Brand New Item');
    // The form is long enough now (Status/listed-on/pricing/etc.) that Save
    // sits below the default test viewport inside the editor's
    // SingleChildScrollView - ensureVisible scrolls it into view first, or
    // tap() would silently hit nothing (see the drawer's identical fix).
    await tester.ensureVisible(find.byKey(const Key('item-editor-save-button')));
    await tester.tap(find.byKey(const Key('item-editor-save-button')));
    await tester.pumpAndSettle();

    final rows = await db.itemsLocalDao.allForDatabase('clearout');
    expect(rows.single.name, 'Brand New Item');
  });

  testWidgets('edit mode: loads existing values and saving updates the row', (tester) async {
    final localId = await db.itemsLocalDao.insertItem(LocalItemsCompanion.insert(
      databaseName: 'clearout',
      name: 'Original Name',
      costPrice: const Value(9.99),
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));

    await tester.pumpWidget(wrap(ItemEditorScreen(localId: localId), db: db));
    await tester.pumpAndSettle();

    expect(find.text('Original Name'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('item-editor-name-field')), 'Updated Name');
    await tester.ensureVisible(find.byKey(const Key('item-editor-save-button')));
    await tester.tap(find.byKey(const Key('item-editor-save-button')));
    await tester.pumpAndSettle();

    final row = await db.itemsLocalDao.getByLocalId(localId);
    expect(row!.name, 'Updated Name');
  });
}
