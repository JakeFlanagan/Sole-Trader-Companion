import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/expenses_repository.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/data/repositories/settings_repository.dart';
import 'package:stc_frontend_flutter/features/expenses/expenses_screen.dart';

import '../../data/repositories/databases_repository_test.dart' show FakeDatabasesApi;
import '../../data/repositories/settings_repository_test.dart' show FakeSettingsApi;
import '../../data/sync/expenses_sync_test.dart' show FakeExpensesApi;

Widget wrap({required AppDatabase db, required FakeExpensesApi api}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      expensesApiProvider.overrideWithValue(api),
      settingsApiProvider.overrideWithValue(FakeSettingsApi()),
      databasesApiProvider.overrideWithValue(
        FakeDatabasesApi()..nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout'),
      ),
    ],
    child: const MaterialApp(home: ExpensesScreen()),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  testWidgets('shows the empty state with no expenses yet', (tester) async {
    await tester.pumpWidget(wrap(db: db, api: FakeExpensesApi()));
    await tester.pumpAndSettle();

    expect(find.text('No expenses yet.'), findsOneWidget);
  });

  testWidgets('adding an expense shows it in the list with its total', (tester) async {
    final api = FakeExpensesApi()..nextCreated = {'id': 1, 'description': 'Tape', 'amount': 4.5, 'version': 1};
    await tester.pumpWidget(wrap(db: db, api: api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('expenses-add-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('expense-description-field')), 'Tape');
    await tester.enterText(find.byKey(const Key('expense-amount-field')), '4.50');
    await tester.tap(find.byKey(const Key('expense-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Tape'), findsOneWidget);
    expect(find.textContaining('4.50'), findsWidgets);
  });

  testWidgets('deleting an expense removes it after confirmation', (tester) async {
    await db.expensesLocalDao.insertExpense(LocalExpensesCompanion.insert(
      databaseName: 'clearout',
      description: const Value('Old expense'),
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));

    await tester.pumpWidget(wrap(db: db, api: FakeExpensesApi()));
    await tester.pumpAndSettle();
    expect(find.text('Old expense'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Old expense'), findsNothing);
  });
}
