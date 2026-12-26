import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/admin_api.dart';
import '../remote/admin_models.dart';

/// One notifier per admin screen, each a thin wrapper over one API call.
///
/// Nothing here caches to disk, and nothing serves a stale value on
/// failure - unlike the user-facing app's repositories, which fall back to
/// a local copy so the shop keeps working on a train. The opposite is
/// right here: an operator acting on a stale user list disables the wrong
/// account. If the backend cannot be reached, this console says so and
/// shows nothing.
///
/// Every mutation refreshes the lists it could have changed. Deleting an
/// account, for instance, refreshes users (it is gone), storage (it left
/// an orphan behind) and the system figures (the counts moved) - because
/// an admin panel that needs a manual refresh to tell the truth is one
/// that will eventually be acted on while lying.

class UsersRepository extends AsyncNotifier<List<AdminUser>> {
  AdminApi get _api => ref.read(adminApiProvider);

  @override
  Future<List<AdminUser>> build() => _api.listUsers();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_api.listUsers);
  }

  Future<void> setDisabled({required int userId, required bool disabled}) async {
    await _api.setUserDisabled(userId: userId, disabled: disabled);
    await _refreshAffected(storage: false);
  }

  /// Returns what the account left behind, so the caller can offer to
  /// clear it while the operator is still thinking about this account
  /// rather than weeks later on the storage screen.
  Future<DeletedAccount> delete(int userId) async {
    final deleted = await _api.deleteUser(userId);
    await _refreshAffected();
    return deleted;
  }

  Future<void> resetPassword({required int userId, required String newPassword}) async {
    await _api.resetPassword(userId: userId, newPassword: newPassword);
    // Sessions ended and any lockout cleared, so both those lists moved.
    await _refreshAffected(storage: false);
    ref.read(lockoutsRepositoryProvider.notifier).refresh();
  }

  Future<int> revokeSessions(int userId) async {
    final revoked = await _api.revokeSessions(userId);
    await _refreshAffected(storage: false);
    return revoked;
  }

  Future<void> _refreshAffected({bool storage = true}) async {
    await refresh();
    ref.read(systemRepositoryProvider.notifier).refresh();
    if (storage) ref.read(storageRepositoryProvider.notifier).refresh();
  }
}

class LockoutsRepository extends AsyncNotifier<List<Lockout>> {
  AdminApi get _api => ref.read(adminApiProvider);

  @override
  Future<List<Lockout>> build() => _api.listLockouts();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_api.listLockouts);
  }

  Future<void> clear(String username) async {
    await _api.clearLockout(username);
    await refresh();
    ref.read(systemRepositoryProvider.notifier).refresh();
  }
}

class SystemRepository extends AsyncNotifier<SystemSnapshot> {
  AdminApi get _api => ref.read(adminApiProvider);

  @override
  Future<SystemSnapshot> build() => _api.system();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_api.system);
  }
}

class StorageRepository extends AsyncNotifier<StorageInventory> {
  AdminApi get _api => ref.read(adminApiProvider);

  @override
  Future<StorageInventory> build() => _api.storage();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_api.storage);
  }

  /// Returns the backup's filename, which is the only evidence the
  /// operator gets that it happened - the file itself lands in the target
  /// user's directory, encrypted, and is not readable from here.
  Future<String> backup({required int userId, required String name}) async {
    final file = await _api.backupDatabase(userId: userId, name: name);
    await refresh();
    return file;
  }

  /// Returns the bytes freed. Unrecoverable: see the backend route's
  /// docstring.
  Future<int> deleteOrphan(int userId) async {
    final freed = await _api.deleteOrphan(userId);
    await refresh();
    ref.read(systemRepositoryProvider.notifier).refresh();
    return freed;
  }
}

final usersRepositoryProvider =
    AsyncNotifierProvider<UsersRepository, List<AdminUser>>(UsersRepository.new);
final lockoutsRepositoryProvider =
    AsyncNotifierProvider<LockoutsRepository, List<Lockout>>(LockoutsRepository.new);
final systemRepositoryProvider =
    AsyncNotifierProvider<SystemRepository, SystemSnapshot>(SystemRepository.new);
final storageRepositoryProvider =
    AsyncNotifierProvider<StorageRepository, StorageInventory>(StorageRepository.new);
