/// Tests for per-tab database selection.
///
/// The bug being fixed: the server's `.active_db` marker is per USER, in
/// that user's own directory, so every tab an account had open shared one
/// "current database" and switching in one tab switched it under the
/// others mid-edit. The client now names the database on every request
/// instead.
///
/// The property that matters most here is the fallback. A tab that has not
/// chosen sends no header at all, which leaves the server on `.active_db`
/// and reproduces the old behaviour exactly. That is what makes the header
/// purely additive rather than a flag day.

library;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_client.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/remote/selected_database.dart';
import 'package:stc_frontend_flutter/data/remote/tab_scoped_storage.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';

import '../repositories/databases_repository_test.dart' show FakeDatabasesApi;

/// Stands in for sessionStorage. The real one only exists in a browser,
/// and these tests run on the Dart VM, where the platform implementation
/// is deliberately a no-op.
class _FakeTabStorage implements TabScopedStorage {
  _FakeTabStorage([this._values = const {}]) : written = {};

  final Map<String, String?> _values;
  final Map<String, String?> written;

  @override
  String? read(String key) => _values[key];

  @override
  void write(String key, String? value) => written[key] = value;
}

/// Captures the headers of the request it is given and answers it locally,
/// so nothing needs a network or a server.
class _CapturingAdapter implements HttpClientAdapter {
  Map<String, List<String>> lastHeaders = const {};

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    lastHeaders = options.headers.map((k, v) => MapEntry(k, [v.toString()]));
    return ResponseBody.fromString('{}', 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('the X-STC-Database header', () {
    late ProviderContainer container;
    late _CapturingAdapter adapter;
    late Dio dio;

    setUp(() {
      container = ProviderContainer();
      adapter = _CapturingAdapter();
      // The interceptor on its own, not the whole apiClientProvider. That
      // one also installs AuthInterceptor, which reaches for token storage
      // over a platform channel that does not exist in a unit test - and
      // none of that is what these tests are about.
      dio = Dio()
        ..httpClientAdapter = adapter
        ..interceptors.add(DatabaseHeaderInterceptor(() => container.read(selectedDatabaseProvider)));
    });

    tearDown(() => container.dispose());

    test('is not sent at all when this tab has not chosen a database', () async {
      await dio.get('/anything');
      expect(adapter.lastHeaders.containsKey(databaseHeader), isFalse,
          reason: 'no header means the server falls back to .active_db, which is the old behaviour');
    });

    test('is sent once this tab has chosen one', () async {
      container.read(selectedDatabaseProvider.notifier).select('tab_one');
      await dio.get('/anything');
      expect(adapter.lastHeaders[databaseHeader], ['tab_one']);
    });

    test('follows a later change without rebuilding the client', () async {
      container.read(selectedDatabaseProvider.notifier).select('first');
      await dio.get('/anything');
      expect(adapter.lastHeaders[databaseHeader], ['first']);

      container.read(selectedDatabaseProvider.notifier).select('second');
      await dio.get('/anything');
      expect(adapter.lastHeaders[databaseHeader], ['second'],
          reason: 'the interceptor reads the provider per request, it does not capture it');
    });
  });

  group('switching database', () {
    late ProviderContainer container;
    late FakeDatabasesApi api;

    setUp(() {
      api = FakeDatabasesApi()
        ..nextList = const DatabasesListResult(databases: ['one', 'two'], active: 'one')
        ..nextActiveName = 'two'
        ..nextCreatedName = 'three';
      container = ProviderContainer(overrides: [databasesApiProvider.overrideWithValue(api)]);
    });

    tearDown(() => container.dispose());

    test('moves this tab, not just the server marker', () async {
      await container.read(databasesRepositoryProvider.future);
      expect(container.read(selectedDatabaseProvider), isNull);

      await container.read(databasesRepositoryProvider.notifier).switchTo(name: 'two');

      expect(container.read(selectedDatabaseProvider), 'two');
      expect(api.calls, contains('switchTo'),
          reason: 'the server is still told, so a NEW tab starts on the same database');
    });

    test('creating a database moves this tab onto it', () async {
      await container.read(databasesRepositoryProvider.future);
      await container.read(databasesRepositoryProvider.notifier).create(name: 'three');
      expect(container.read(selectedDatabaseProvider), 'three',
          reason: 'the backend makes a new database active, so the tab must follow or appear stuck');
    });

    test('deleting the database this tab is on clears the selection', () async {
      await container.read(databasesRepositoryProvider.future);
      container.read(selectedDatabaseProvider.notifier).select('two');

      await container.read(databasesRepositoryProvider.notifier).delete(name: 'two');

      expect(container.read(selectedDatabaseProvider), isNull,
          reason: 'holding a deleted name would make every request from this tab a 404');
    });

    test('deleting a different database leaves this tab where it is', () async {
      await container.read(databasesRepositoryProvider.future);
      container.read(selectedDatabaseProvider.notifier).select('one');

      await container.read(databasesRepositoryProvider.notifier).delete(name: 'two');

      expect(container.read(selectedDatabaseProvider), 'one');
    });
  });

  group('effectiveDatabaseProvider', () {
    test('prefers this tab\'s choice over the server\'s active database', () async {
      final api = FakeDatabasesApi()
        ..nextList = const DatabasesListResult(databases: ['server_active', 'mine'], active: 'server_active');
      final container = ProviderContainer(overrides: [databasesApiProvider.overrideWithValue(api)]);
      addTearDown(container.dispose);

      await container.read(databasesRepositoryProvider.future);
      expect(container.read(effectiveDatabaseProvider), 'server_active');

      container.read(selectedDatabaseProvider.notifier).select('mine');
      expect(container.read(effectiveDatabaseProvider), 'mine',
          reason: 'local rows must be scoped by the same name the header sends');
    });
  });

  group('surviving a page reload', () {
    // On web a tab that reloads used to fall back to the account's
    // .active_db, quietly moving the user off the database they were on.
    // sessionStorage is per-tab and survives a reload, which is exactly
    // the lifetime this selection wants. localStorage would be shared
    // across tabs and would recreate the original bug one layer out.
    const key = 'stc.selected-database';

    test('a tab restores the database it was on before the reload', () {
      final container = ProviderContainer(overrides: [
        tabScopedStorageProvider.overrideWithValue(_FakeTabStorage({key: 'clearout'})),
      ]);
      addTearDown(container.dispose);

      expect(container.read(selectedDatabaseProvider), 'clearout');
    });

    test('a tab with nothing stored still starts unchosen, sending no header', () {
      final container = ProviderContainer(overrides: [
        tabScopedStorageProvider.overrideWithValue(_FakeTabStorage()),
      ]);
      addTearDown(container.dispose);

      expect(container.read(selectedDatabaseProvider), isNull);
    });

    test('choosing a database writes it through, and clearing writes null', () {
      final storage = _FakeTabStorage();
      final container = ProviderContainer(overrides: [
        tabScopedStorageProvider.overrideWithValue(storage),
      ]);
      addTearDown(container.dispose);

      container.read(selectedDatabaseProvider.notifier).select('clearout');
      expect(storage.written[key], 'clearout');

      container.read(selectedDatabaseProvider.notifier).select(null);
      expect(storage.written[key], isNull,
          reason: 'falling back to the account default has to be remembered too');
    });

    test('a restored database the account no longer has is dropped', () async {
      // Another tab deleted it while this one was closed. Left set it goes
      // out as a header on every request and 404s against a database that
      // is not there.
      final api = FakeDatabasesApi()
        ..nextList = const DatabasesListResult(databases: ['one', 'two'], active: 'one');
      final container = ProviderContainer(overrides: [
        databasesApiProvider.overrideWithValue(api),
        tabScopedStorageProvider.overrideWithValue(_FakeTabStorage({key: 'deleted-elsewhere'})),
      ]);
      addTearDown(container.dispose);

      expect(container.read(selectedDatabaseProvider), 'deleted-elsewhere');
      await container.read(databasesRepositoryProvider.future);

      expect(container.read(selectedDatabaseProvider), isNull,
          reason: 'the server list is the first authority on whether it still exists');
    });

    test('a restored database the account still has survives', () async {
      final api = FakeDatabasesApi()
        ..nextList = const DatabasesListResult(databases: ['one', 'two'], active: 'one');
      final container = ProviderContainer(overrides: [
        databasesApiProvider.overrideWithValue(api),
        tabScopedStorageProvider.overrideWithValue(_FakeTabStorage({key: 'two'})),
      ]);
      addTearDown(container.dispose);

      await container.read(databasesRepositoryProvider.future);

      expect(container.read(selectedDatabaseProvider), 'two',
          reason: 'the whole point is that the reload does not move the tab');
    });

    test('a database chosen in this session is never second-guessed', () async {
      // The reconcile must not fight create(): the backend makes a new
      // database active, and a list fetched a moment earlier cannot know
      // about it yet. Only a RESTORED value is ever dropped.
      final api = FakeDatabasesApi()
        ..nextList = const DatabasesListResult(databases: ['one', 'two'], active: 'one')
        ..nextCreatedName = 'three';
      final container = ProviderContainer(overrides: [
        databasesApiProvider.overrideWithValue(api),
        tabScopedStorageProvider.overrideWithValue(_FakeTabStorage({key: 'two'})),
      ]);
      addTearDown(container.dispose);

      await container.read(databasesRepositoryProvider.future);
      await container.read(databasesRepositoryProvider.notifier).create(name: 'three');

      expect(container.read(selectedDatabaseProvider), 'three');
    });
  });

}
