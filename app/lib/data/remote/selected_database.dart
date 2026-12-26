import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/databases_repository.dart';
import 'tab_scoped_storage.dart';

/// The HTTP header naming which of the account's databases a request
/// should run against. See the backend's README, "Choosing a database per
/// request".
const String databaseHeader = 'X-STC-Database';

/// Zone key that pins requests to one database, whatever the tab has open.
///
/// The sync engine runs every push and pull inside [runForDatabase] with
/// the database the change (or download) belongs to. Without it, a change
/// queued while database A was open would be sent to database B if the
/// user switched before it synced, and a pull interrupted by a switch would
/// store B's records under A's name. The pin travels with the request's
/// async chain, so it reaches [DatabaseHeaderInterceptor] however deep the
/// call is.
const Object syncDatabaseZoneKey = #stcSyncDatabase;

/// Runs [body] with every request it makes sent to [databaseName].
T runForDatabase<T>(String databaseName, T Function() body) =>
    runZoned(body, zoneValues: {syncDatabaseZoneKey: databaseName});

/// The database pinned by [runForDatabase] for the current call, if any.
String? pinnedDatabase() {
  final pinned = Zone.current[syncDatabaseZoneKey];
  return pinned is String && pinned.isNotEmpty ? pinned : null;
}

/// Which database THIS tab is looking at.
///
/// The bug this exists to fix: the server keeps an `.active_db` marker per
/// USER, in that user's own directory, so every tab an account has open
/// shares it. Switching database in one tab silently switched it under the
/// others, mid-edit. Any current-database the server holds is shared by
/// definition, so the fix is for each client to say which one it means, on
/// every request.
///
/// Backed by per-tab storage: `sessionStorage` on web, nothing at all
/// anywhere else, because a desktop launch is already its own process.
/// See [TabScopedStorage].
///
/// sessionStorage and emphatically not `localStorage`. localStorage is
/// shared across every tab on an origin, so using it would recreate the
/// exact bug this exists to fix, one layer further out. sessionStorage is
/// scoped to the tab AND survives a reload, so a refresh no longer drops
/// the tab back to the account's `.active_db`.
///
/// Null means "this tab has not chosen", which is not the same as "no
/// database". A null selection sends no header at all, and the server
/// falls back to `.active_db` exactly as it always did. That is also what
/// a tab gets when storage is unavailable, so a browser refusing to store
/// anything degrades to the old behaviour rather than breaking.
class SelectedDatabase extends Notifier<String?> {
  /// True while the current value is one restored from storage that the
  /// server's database list has not yet vouched for. See
  /// [reconcileWithServerList].
  bool _restoredUnverified = false;

  TabScopedStorage get _storage => ref.read(tabScopedStorageProvider);

  @override
  String? build() {
    final restored = _storage.read(_selectedDatabaseStorageKey);
    _restoredUnverified = restored != null;
    return restored;
  }

  /// Points this tab at [name], or at nothing when null, and remembers it.
  ///
  /// A method rather than a bare settable `state` (which is what this was,
  /// as a StateProvider) so that persisting cannot be forgotten. There are
  /// five assignment sites in DatabasesRepository alone, and a sixth added
  /// later would otherwise silently not survive a reload - the exact class
  /// of bug that is invisible until someone refreshes at the wrong moment.
  void select(String? name) {
    _restoredUnverified = false;
    state = name;
    _storage.write(_selectedDatabaseStorageKey, name);
  }

  /// Drops a RESTORED selection that the account no longer has.
  ///
  /// Persistence introduced a value that can outlive the thing it names:
  /// another tab may have deleted that database while this one was closed.
  /// Left set it goes out as a header on every request and 404s, and local
  /// rows get scoped to a dead name at the same time.
  ///
  /// Deliberately narrow. It only ever second-guesses a value restored
  /// from storage, once, and never a choice made during this session. A
  /// blanket "clear anything the latest list does not contain" would fight
  /// [DatabasesRepository.create], where the tab is pointed at a database
  /// that a list fetched a moment earlier cannot know about yet.
  void reconcileWithServerList(List<String> databases) {
    if (!_restoredUnverified) return;
    _restoredUnverified = false;
    final current = state;
    if (current != null && !databases.contains(current)) select(null);
  }
}

final selectedDatabaseProvider =
    NotifierProvider<SelectedDatabase, String?>(SelectedDatabase.new);

/// Namespaced because sessionStorage is shared with anything else served
/// from this origin.
const String _selectedDatabaseStorageKey = 'stc.selected-database';

/// The database name to scope LOCAL drift rows by: this tab's choice if it
/// has made one, otherwise whatever the server says is active.
///
/// Local rows are already tagged with a database name (see
/// SyncOutboxEntries.databaseName and the per-database DAO queries), so
/// two tabs on different databases read different rows out of the one
/// shared local database. This provider is what keeps that tag in step
/// with the header the same tab is sending, which is the part that has to
/// match or rows sync into the wrong place.
/// Synchronous form, for call sites that already read the database list
/// synchronously and tolerate an empty string while it is still loading.
final effectiveDatabaseProvider = Provider<String>((ref) {
  final selected = ref.watch(selectedDatabaseProvider);
  if (selected != null) return selected;
  return ref.watch(databasesRepositoryProvider).value?.active ?? '';
});

/// The awaiting equivalent, for a call site that must not proceed on a
/// placeholder name.
///
/// Deliberately a function taking `ref`, not another provider. Introducing
/// a FutureProvider layer here meant a repository's build() initialised it
/// mid-frame, which reached back into the database list while that was
/// itself settling, and Riverpod threw "setState() called during build".
/// Inlining keeps the dependency graph exactly the shape it was before the
/// header existed, with only the short-circuit added.
///
/// The distinction from [effectiveDatabaseProvider] is not cosmetic.
/// Anything that keys stored data by database name - the remote cache, the
/// sync outbox - has to wait for the real name, because writing a row
/// under '' and reading it back under 'clearout' loses it silently.
Future<String> effectiveDatabaseName(Ref ref) async {
  final selected = ref.watch(selectedDatabaseProvider);
  if (selected != null) return selected;
  return (await ref.watch(databasesRepositoryProvider.future)).active ?? '';
}
