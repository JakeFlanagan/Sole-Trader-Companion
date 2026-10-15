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
    expect(find.byKey(const Key('connection-url-field')), findsNothing);

    // Re-opening pre-fills from baseUrlProvider, proving the provider (not
    // just storage) was updated by the save above. Shown as just the
    // domain, since https:// and /api/v1 are filled in around it.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('new.example.com'), findsOneWidget);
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
    expect(find.byKey(const Key('connection-url-field')), findsNothing);
  });

  testWidgets('an empty URL shows a validation error and does not save', (tester) async {
    final storage = FakeServerConfigStorage();
    await tester.pumpWidget(wrap(storage, (_) async => true));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('connection-url-field')), '');
    await tester.tap(find.byKey(const Key('connection-test-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a server address.'), findsOneWidget);
    expect(storage.saved, isNull);
  });

  testWidgets('the close button shuts the dialog without saving', (tester) async {
    final storage = FakeServerConfigStorage();
    await tester.pumpWidget(wrap(storage, (_) async => true));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('connection-url-field')), 'https://ignored.example.com');
    await tester.tap(find.byKey(const Key('connection-close-button')));
    await tester.pumpAndSettle();

    expect(storage.saved, isNull);
    expect(find.byKey(const Key('connection-url-field')), findsNothing);
  });

  testWidgets('a bare domain is saved as a full https URL ending in /api/v1', (tester) async {
    final storage = FakeServerConfigStorage();
    await tester.pumpWidget(wrap(storage, (_) async => true));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('connection-url-field')), 'stc.example.com');
    await tester.tap(find.byKey(const Key('connection-test-save-button')));
    await tester.pumpAndSettle();

    expect(storage.saved, 'https://stc.example.com/api/v1');
  });

  group('serverUrlFromInput', () {
    test('adds https:// and /api/v1 around a bare domain', () {
      expect(serverUrlFromInput(' stc.example.com/ '), 'https://stc.example.com/api/v1');
      expect(serverUrlFromInput('stc.example.com:8443'), 'https://stc.example.com:8443/api/v1');
    });

    test('keeps a full URL that was pasted in whole', () {
      expect(serverUrlFromInput('https://stc.example.com/api/v1'), 'https://stc.example.com/api/v1');
    });

    test('keeps an explicit http scheme for local testing', () {
      expect(serverUrlFromInput('http://localhost:5000'), 'http://localhost:5000/api/v1');
    });

    test('is empty for empty input', () {
      expect(serverUrlFromInput('   '), '');
    });
  });

  group('serverInputFromUrl', () {
    test('shows just the host for the usual https + /api/v1 shape', () {
      expect(serverInputFromUrl('https://db.sole-traders.uk/api/v1'), 'db.sole-traders.uk');
      expect(serverInputFromUrl('https://stc.example.com:8443/api/v1'), 'stc.example.com:8443');
    });

    test('shows anything unusual in full', () {
      expect(serverInputFromUrl('http://localhost:5000/api/v1'), 'http://localhost:5000/api/v1');
      expect(serverInputFromUrl('https://stc.example.com/custom'), 'https://stc.example.com/custom');
    });
  });
}
