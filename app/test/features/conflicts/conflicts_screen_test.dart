import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/db/app_database.dart';
import 'package:stc_frontend_flutter/data/repositories/items_repository.dart' show appDatabaseProvider;
import 'package:stc_frontend_flutter/features/conflicts/conflicts_screen.dart';

Widget wrap({required AppDatabase db}) {
  return ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(db)],
    child: const MaterialApp(home: ConflictsScreen()),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  tearDown(() => db.close());

  testWidgets('shows the empty state with no conflicts', (tester) async {
    await tester.pumpWidget(wrap(db: db));
    await tester.pumpAndSettle();

    expect(find.text('No sync conflicts. Everything is up to date.'), findsOneWidget);
  });

  testWidgets('keep-mine re-queues the outbox entry and removes the conflict card', (tester) async {
    final localId = await db.expensesLocalDao.insertExpense(LocalExpensesCompanion.insert(
      databaseName: 'clearout',
      description: const Value('Mine'),
      serverId: const Value(5),
      syncStatus: const Value('conflicted'),
      version: const Value(3),
      createdAt: '2026-01-01 00:00:00',
      updatedAt: '2026-01-01 00:00:00',
    ));
    await db.syncOutboxDao.recordConflict(SyncConflictsCompanion.insert(
      resourceType: 'expense',
      localId: localId,
      localPayload: '{"description":"Mine"}',
      serverPayload: '{"description":"Theirs"}',
      serverVersion: 4,
      detectedAt: '2026-01-02 00:00:00',
    ));

    await tester.pumpWidget(wrap(db: db));
    await tester.pumpAndSettle();
    expect(find.textContaining('expense #'), findsOneWidget);

    await tester.tap(find.byKey(Key('conflict-keep-mine-${(await db.syncOutboxDao.allConflicts('')).single.id}')));
    await tester.pumpAndSettle();

    expect(find.text('No sync conflicts. Everything is up to date.'), findsOneWidget);
    expect(await db.syncOutboxDao.pendingEntries(''), isNotEmpty);
  });
}
