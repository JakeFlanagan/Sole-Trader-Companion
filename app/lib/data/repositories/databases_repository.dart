import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/api_client.dart';
import '../remote/databases_api.dart';
import '../remote/selected_database.dart';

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
    // Reconciled here because this is the first moment the authoritative
    // list exists, and because it runs after the awaits above rather than
    // during a synchronous build - writing to another provider mid-frame
    // is what produced "setState() called during build" the first time
    // this feature was built. What it does and does not touch is
    // explained on SelectedDatabase.reconcileWithServerList.
    ref.read(selectedDatabaseProvider.notifier).reconcileWithServerList(result.databases);
    return DatabasesState(databases: result.databases, active: result.active, backups: backups);
  }

  @override
  Future<DatabasesState> build() => _fetch();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  /// Creates a database. The backend makes a newly created database
  /// active, so this tab follows it - otherwise the tab would still be
  /// sending the old name in its header and appear not to have moved.
  Future<void> create({required String name}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.create(name: name);
      ref.read(selectedDatabaseProvider.notifier).select(name);
      return _fetch();
    });
  }

  /// Switches this tab to `name`, and tells the server about it too.
  ///
  /// Both halves matter and they do different jobs. Setting
  /// [selectedDatabaseProvider] is what changes THIS tab: every subsequent
  /// request carries the header, and local rows are scoped to match. The
  /// server call updates `.active_db`, which is now only a default - what
  /// a NEW tab, or one that has not chosen, starts on.
  ///
  /// Set locally first. If the server call fails, the tab has still moved
  /// where the user asked, and the header means every request from it goes
  /// to the right database regardless of what `.active_db` says.
  Future<void> switchTo({required String name}) async {
    ref.read(selectedDatabaseProvider.notifier).select(name);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.switchTo(name: name);
      return _fetch();
    });
  }

  /// Deletes a database. If this tab happened to be pointing at it, drop
  /// the selection so the tab falls back to the server's active one -
  /// leaving it set would make every request from this tab a 404 against
  /// a database that no longer exists.
  Future<void> delete({required String name}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.delete(name: name);
      if (ref.read(selectedDatabaseProvider) == name) {
        ref.read(selectedDatabaseProvider.notifier).select(null);
      }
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
      // Import creates the database AND makes it active server-side, so
      // this tab follows it for the same reason create() does.
      ref.read(selectedDatabaseProvider.notifier).select(name);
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
