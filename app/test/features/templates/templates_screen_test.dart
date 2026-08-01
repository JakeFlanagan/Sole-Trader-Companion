import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/templates_repository.dart';
import 'package:stc_frontend_flutter/features/templates/templates_screen.dart';

import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../../data/sync/templates_sync_test.dart' show FakeTemplatesApi;

Widget wrap({required AppDatabase db, required FakeTemplatesApi api}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      templatesApiProvider.overrideWithValue(api),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ],
    child: const MaterialApp(home: TemplatesScreen()),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  testWidgets('shows the empty state with no templates yet', (tester) async {
    await tester.pumpWidget(wrap(db: db, api: FakeTemplatesApi()));
    await tester.pumpAndSettle();

    expect(find.text('No templates yet.'), findsOneWidget);
  });

  testWidgets('adding a template shows it in the list', (tester) async {
    final api = FakeTemplatesApi()..nextCreated = {'id': 1, 'category': 'Retro Gaming', 'text': 'Great condition', 'version': 1};
    await tester.pumpWidget(wrap(db: db, api: api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('templates-add-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('template-category-field')), 'Retro Gaming');
    await tester.enterText(find.byKey(const Key('template-text-field')), 'Great condition');
    await tester.tap(find.byKey(const Key('template-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Retro Gaming'), findsOneWidget);
  });

  testWidgets('deleting a template removes it after confirmation', (tester) async {
    await db.templatesLocalDao.insertTemplate(LocalTemplatesCompanion.insert(
      databaseName: 'clearout',
      category: const Value('Old Category'),
      createdAt: '2026-01-01 00:00:00',
    ));

    await tester.pumpWidget(wrap(db: db, api: FakeTemplatesApi()));
    await tester.pumpAndSettle();
    expect(find.text('Old Category'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Old Category'), findsNothing);
  });
}
