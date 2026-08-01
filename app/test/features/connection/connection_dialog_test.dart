import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/server_config_storage.dart';
import 'package:stc_frontend_flutter/data/remote/health_check.dart';
import 'package:stc_frontend_flutter/features/connection/connection_dialog.dart';

class FakeServerConfigStorage implements ServerConfigStorage {
  String? saved;

  @override
  Future<String?> readBaseUrl() async => saved;

  @override
  Future<void> saveBaseUrl(String url) async => saved = url;
}

Widget wrap(FakeServerConfigStorage storage, HealthCheckFn healthCheck) {
  return ProviderScope(
    overrides: [
      serverConfigStorageProvider.overrideWithValue(storage),
      healthCheckProvider.overrideWithValue(healthCheck),
    ],
    child: MaterialApp(
      home: Consumer(
        builder: (context, ref, _) => ElevatedButton(
          onPressed: () => showConnectionDialog(context, ref),
          child: const Text('open'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('saving a reachable URL persists it and updates baseUrlProvider', (tester) async {
    final storage = FakeServerConfigStorage();
    await tester.pumpWidget(wrap(storage, (_) async => true));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('connection-url-field')), 'https://new.example.com/api/v1');
    await tester.tap(find.byKey(const Key('connection-test-save-button')));
    await tester.pumpAndSettle();

    expect(storage.saved, 'https://new.example.com/api/v1');
    expect(find.byType(AlertDialog), findsNothing);

    // Re-opening pre-fills from baseUrlProvider, proving the provider (not
    // just storage) was updated by the save above.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('https://new.example.com/api/v1'), findsOneWidget);
  });

  testWidgets('an unreachable URL shows an error and offers Save anyway', (tester) async {
    final storage = FakeServerConfigStorage();
    await tester.pumpWidget(wrap(storage, (_) async => false));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('connection-url-field')), 'https://down.example.com/api/v1');
    await tester.tap(find.byKey(const Key('connection-test-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Could not reach this server.'), findsOneWidget);
    expect(storage.saved, isNull);

    await tester.tap(find.byKey(const Key('connection-save-anyway-button')));
    await tester.pumpAndSettle();

    expect(storage.saved, 'https://down.example.com/api/v1');
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('an empty URL shows a validation error and does not save', (tester) async {
    final storage = FakeServerConfigStorage();
    await tester.pumpWidget(wrap(storage, (_) async => true));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('connection-url-field')), '');
    await tester.tap(find.byKey(const Key('connection-test-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a server URL.'), findsOneWidget);
    expect(storage.saved, isNull);
  });

  testWidgets('Cancel closes the dialog without saving', (tester) async {
    final storage = FakeServerConfigStorage();
    await tester.pumpWidget(wrap(storage, (_) async => true));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('connection-url-field')), 'https://ignored.example.com');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(storage.saved, isNull);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
