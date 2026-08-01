import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/api_client.dart';
import '../remote/databases_api.dart';

class DatabasesState {
  const DatabasesState({
    required this.databases,
    required this.active,
    required this.backups,
  });

  final List<String> databases;
  final String? active;
  final List<DatabaseBackup> backups;
}

final databasesApiProvider = Provider<DatabasesApi>((ref) {
  return DioDatabasesApi(ref.watch(apiClientProvider));
});

class DatabasesRepository extends AsyncNotifier<DatabasesState> {
  DatabasesApi get _api => ref.read(databasesApiProvider);

  Future<DatabasesState> _fetch() async {
    final result = await _api.list();
    final backups = await _api.listBackups();
    return DatabasesState(databases: result.databases, active: result.active, backups: backups);
  }

  @override
  Future<DatabasesState> build() => _fetch();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> create({required String name}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.create(name: name);
      return _fetch();
    });
  }

  Future<void> switchTo({required String name}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.switchTo(name: name);
      return _fetch();
    });
  }

  Future<void> delete({required String name}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.delete(name: name);
      return _fetch();
    });
  }

  /// Takes an on-demand backup of the active database, returning the
  /// created file's name (null on failure - the failure itself surfaces
  /// through [state], same as every other mutator here, and is shown by
  /// the screen's `ref.listen` SnackBar).
  Future<String?> backup() async {
    String? file;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      file = await _api.backup();
      return _fetch();
    });
    return file;
  }

  Future<void> restoreBackup({required String file}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.restoreBackup(file: file);
      return _fetch();
    });
  }

  Future<void> deleteBackup({required String file}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.deleteBackup(file: file);
      return _fetch();
    });
  }

  /// The counterpart to [backup]/export: decrypts an uploaded export with
  /// `password` and creates it as a new, active database named `name` (see
  /// `POST /databases/import`).
  Future<void> importDatabase({
    required List<int> bytes,
    required String filename,
    required String name,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.importDatabase(bytes: bytes, filename: filename, name: name, password: password);
      return _fetch();
    });
  }

  /// Downloads the active database, encrypted with `password` (see
  /// `POST /databases/export`). Doesn't touch [state] - nothing about the
  /// database list/active db/backups changes as a result, so unlike every
  /// other mutator here this just forwards to the API and lets the caller
  /// handle its own errors directly (no `ref.listen` SnackBar for this one).
  Future<List<int>> exportDatabase({required String password}) {
    return _api.exportDatabase(password: password);
  }
}

final databasesRepositoryProvider = AsyncNotifierProvider<DatabasesRepository, DatabasesState>(DatabasesRepository.new);
