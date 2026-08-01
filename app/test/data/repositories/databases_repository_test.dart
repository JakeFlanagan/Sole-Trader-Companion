import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_exception.dart';
import 'package:stc_frontend_flutter/data/remote/databases_api.dart';
import 'package:stc_frontend_flutter/data/repositories/databases_repository.dart';

class FakeDatabasesApi implements DatabasesApi {
  DatabasesListResult nextList = const DatabasesListResult(databases: [], active: null);
  List<DatabaseBackup> nextBackups = const [];
  String? nextCreatedName;
  String? nextActiveName;
  String? nextBackupFile;
  List<int> nextExportBytes = const [];
  String? nextImportedName;
  ApiException? nextError;
  final List<String> calls = [];
  final List<String> nameArgs = [];

  @override
  Future<DatabasesListResult> list() async {
    calls.add('list');
    if (nextError != null) throw nextError!;
    return nextList;
  }

  @override
  Future<String> create({required String name}) async {
    calls.add('create');
    nameArgs.add(name);
    if (nextError != null) throw nextError!;
    return nextCreatedName!;
  }

  @override
  Future<String> switchTo({required String name}) async {
    calls.add('switchTo');
    nameArgs.add(name);
    if (nextError != null) throw nextError!;
    return nextActiveName!;
  }

  @override
  Future<void> delete({required String name}) async {
    calls.add('delete');
    nameArgs.add(name);
    if (nextError != null) throw nextError!;
  }

  @override
  Future<String> backup() async {
    calls.add('backup');
    if (nextError != null) throw nextError!;
    return nextBackupFile!;
  }

  @override
  Future<List<DatabaseBackup>> listBackups() async {
    calls.add('listBackups');
    if (nextError != null) throw nextError!;
    return nextBackups;
  }

  @override
  Future<void> restoreBackup({required String file}) async {
    calls.add('restoreBackup');
    nameArgs.add(file);
    if (nextError != null) throw nextError!;
  }

  @override
  Future<void> deleteBackup({required String file}) async {
    calls.add('deleteBackup');
    nameArgs.add(file);
    if (nextError != null) throw nextError!;
  }

  @override
  Future<List<int>> exportDatabase({required String password}) async {
    calls.add('exportDatabase');
    if (nextError != null) throw nextError!;
    return nextExportBytes;
  }

  @override
  Future<String> importDatabase({
    required List<int> bytes,
    required String filename,
    required String name,
    required String password,
  }) async {
    calls.add('importDatabase');
    nameArgs.add(name);
    if (nextError != null) throw nextError!;
    return nextImportedName!;
  }
}

void main() {
  late FakeDatabasesApi fakeApi;
  late ProviderContainer container;

  setUp(() {
    fakeApi = FakeDatabasesApi();
    container = ProviderContainer(overrides: [databasesApiProvider.overrideWithValue(fakeApi)]);
  });

  tearDown(() => container.dispose());

  test('build() loads the initial list', () async {
    fakeApi.nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');

    final state = await container.read(databasesRepositoryProvider.future);

    expect(state.databases, ['clearout']);
    expect(state.active, 'clearout');
  });

  test('build() with no databases yields an empty list and null active', () async {
    final state = await container.read(databasesRepositoryProvider.future);

    expect(state.databases, isEmpty);
    expect(state.active, isNull);
  });

  test('create() calls the API then refetches the list', () async {
    fakeApi.nextList = const DatabasesListResult(databases: [], active: null);
    await container.read(databasesRepositoryProvider.future);

    fakeApi.nextCreatedName = 'sole_trader';
    fakeApi.nextList = const DatabasesListResult(databases: ['sole_trader'], active: 'sole_trader');

    await container.read(databasesRepositoryProvider.notifier).create(name: 'Sole Trader');

    expect(fakeApi.nameArgs, ['Sole Trader']);
    final state = container.read(databasesRepositoryProvider);
    expect(state.value?.databases, ['sole_trader']);
    expect(state.value?.active, 'sole_trader');
  });

  test('create() failure leaves state as AsyncError', () async {
    await container.read(databasesRepositoryProvider.future);
    fakeApi.nextError = const ApiException('Already exists', statusCode: 409);

    await container.read(databasesRepositoryProvider.notifier).create(name: 'clearout');

    final state = container.read(databasesRepositoryProvider);
    expect(state.hasError, isTrue);
  });

  test('switchTo() calls the API then refetches the list with the new active', () async {
    fakeApi.nextList = const DatabasesListResult(databases: ['clearout', 'sole_trader'], active: 'clearout');
    await container.read(databasesRepositoryProvider.future);

    fakeApi.nextActiveName = 'sole_trader';
    fakeApi.nextList = const DatabasesListResult(databases: ['clearout', 'sole_trader'], active: 'sole_trader');

    await container.read(databasesRepositoryProvider.notifier).switchTo(name: 'sole_trader');

    expect(fakeApi.nameArgs, ['sole_trader']);
    final state = container.read(databasesRepositoryProvider);
    expect(state.value?.active, 'sole_trader');
  });

  test('delete() calls the API then refetches the list without the deleted database', () async {
    fakeApi.nextList = const DatabasesListResult(databases: ['clearout', 'old_db'], active: 'clearout');
    await container.read(databasesRepositoryProvider.future);

    fakeApi.nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');

    await container.read(databasesRepositoryProvider.notifier).delete(name: 'old_db');

    expect(fakeApi.nameArgs, ['old_db']);
    final state = container.read(databasesRepositoryProvider);
    expect(state.value?.databases, ['clearout']);
  });

  test('refresh() re-fetches the list on demand', () async {
    fakeApi.nextList = const DatabasesListResult(databases: ['clearout'], active: 'clearout');
    await container.read(databasesRepositoryProvider.future);

    fakeApi.nextList = const DatabasesListResult(databases: ['clearout', 'new_one'], active: 'clearout');
    await container.read(databasesRepositoryProvider.notifier).refresh();

    final state = container.read(databasesRepositoryProvider);
    expect(state.value?.databases, ['clearout', 'new_one']);
    expect(fakeApi.calls.where((c) => c == 'list').length, 2);
  });
}
