import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../repositories/databases_repository.dart';

/// The HTTP header naming which of the account's databases a request
/// should run against. See the backend's README, "Choosing a database per
/// request".
const String databaseHeader = 'X-STC-Database';

/// Which database THIS tab is looking at.
///
/// The bug this exists to fix: the server keeps an `.active_db` marker per
/// USER, in that user's own directory, so every tab an account has open
/// shares it. Switching database in one tab silently switched it under the
/// others, mid-edit. Any current-database the server holds is shared by
/// definition, so the fix is for each client to say which one it means, on
/// every request.
///
/// Deliberately held in memory and nowhere else. On web each tab is its
/// own JavaScript context, and on desktop each launch is its own process,
/// so an in-memory provider is already per-tab without any storage at all.
///
/// The obvious alternative, `localStorage`, would be actively wrong: it is
/// shared across every tab on an origin, so it recreates the exact bug
/// this is here to fix, one layer further out. `sessionStorage` IS per-tab
/// and would additionally survive a page refresh, which this does not - a
/// refresh currently falls back to the account's `.active_db`. That is the
/// same behaviour as before this existed, so it is a missing nicety rather
/// than a regression, and it is not worth a web-only dependency until
/// someone asks for it.
///
/// Null means "this tab has not chosen", which is not the same as "no
/// database". A null selection sends no header at all, and the server
/// falls back to `.active_db` exactly as it always did.
final selectedDatabaseProvider = StateProvider<String?>((ref) => null);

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
