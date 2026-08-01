import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/expenses_local_dao.dart';
import 'daos/item_history_local_dao.dart';
import 'daos/items_local_dao.dart';
import 'daos/remote_cache_dao.dart';
import 'daos/settings_local_dao.dart';
import 'daos/sync_outbox_dao.dart';
import 'daos/templates_local_dao.dart';
import 'tables/local_activity_log.dart';
import 'tables/local_expenses.dart';
import 'tables/local_items.dart';
import 'tables/local_price_history.dart';
import 'tables/local_sale_history.dart';
import 'tables/local_settings.dart';
import 'tables/local_templates.dart';
import 'tables/remote_cache.dart';
import 'tables/sync_conflicts.dart';
import 'tables/sync_outbox_entries.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    LocalItems,
    LocalPriceHistory,
    LocalSaleHistory,
    LocalActivityLog,
    LocalExpenses,
    LocalTemplates,
    LocalSettings,
    RemoteCache,
    SyncOutboxEntries,
    SyncConflicts,
  ],
  daos: [
    ItemsLocalDao,
    ItemHistoryLocalDao,
    SyncOutboxDao,
    ExpensesLocalDao,
    TemplatesLocalDao,
    SettingsLocalDao,
    RemoteCacheDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection(''));

  /// The constructor `appDatabaseProvider` actually uses in production.
  /// Each backend account gets its own physical sqlite file - not a shared
  /// one with an in-row account column - so two accounts sharing a device
  /// can never see (or, worse, sync-push into) each other's locally-cached
  /// data, even if they happen to pick identical "database" names on the
  /// backend (every local table here is keyed by that name string, not by
  /// which account owns it - see local_items.dart etc.). Physical
  /// separation was chosen over adding an account column to every table
  /// (and to the sync outbox/conflicts tables, and re-scoping every DAO
  /// query) because it can't be defeated by a future query that forgets to
  /// filter by it - there's nothing to forget.
  AppDatabase.forAccount(String accountKey) : super(_openConnection(accountKey));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) => m.createAll(),
      onUpgrade: (m, from, to) async {
        // v1 -> v2: added Expenses/Templates/Settings/Conflicts screens'
        // local tables. Existing installs (schemaVersion 1, items-only)
        // need these created explicitly - onCreate only runs for a
        // brand-new database file, so without this an upgraded install
        // would keep hitting "no such table" at runtime instead of ever
        // getting them.
        if (from < 2) {
          await m.createTable(localExpenses);
          await m.createTable(localTemplates);
          await m.createTable(localSettings);
          await m.createTable(remoteCache);
        }
        // v2 -> v3: added SyncOutboxEntries.databaseName/
        // SyncConflicts.databaseName (see those tables' docstrings) so
        // pending entries and conflicts can be scoped to whichever
        // database is currently active instead of always draining/showing
        // every database an account has. Existing rows get the column's
        // own default ('') via addColumn, which every query against it
        // already treats as "matches every database" - so pre-migration
        // rows keep draining/showing exactly as before, they just don't
        // get the new per-database scoping until they're next
        // re-enqueued.
        if (from < 3) {
          await m.addColumn(syncOutboxEntries, syncOutboxEntries.databaseName);
          await m.addColumn(syncConflicts, syncConflicts.databaseName);
        }
      },
    );
  }

  static QueryExecutor _openConnection(String accountKey) {
    return LazyDatabase(() async {
      // Not getApplicationDocumentsDirectory(): on Linux that resolves to
      // the user's actual, visible ~/Documents folder (it's an XDG user
      // directory there, unlike the private per-app sandbox it is on
      // iOS/Android/macOS) - so stc*.sqlite files were showing up
      // directly in the user's Documents. getApplicationSupportDirectory
      // is the private, app-only location (~/.local/share/<app> on
      // Linux) every platform actually intends for this kind of data.
      final supportDir = await getApplicationSupportDirectory();
      final legacyDir = await getApplicationDocumentsDirectory();
      final filename = accountKey.isEmpty ? 'stc.sqlite' : 'stc_$accountKey.sqlite';
      final file = File(p.join(supportDir.path, filename));

      if (!await file.exists()) {
        // Nothing at the new location yet - look for something to inherit
        // from instead of starting empty, checked in priority order:
        //  1. This exact file, still sitting in ~/Documents from before
        //     this fix (see the comment above).
        //  2. For a per-account file specifically: the pre-account-
        //     scoping shared stc.sqlite (in whichever of the two
        //     directories it happens to be in) - see
        //     AppDatabase.forAccount's docstring. Whichever account is
        //     the first to open the app after upgrading inherits that
        //     shared file's contents (including anything not yet synced
        //     to the server) instead of silently losing them; every
        //     account after the first (and this same account on every
        //     later launch, since `file` now already exists) gets its
        //     own, already-isolated file.
        final candidates = [
          File(p.join(legacyDir.path, filename)),
          if (accountKey.isNotEmpty) File(p.join(supportDir.path, 'stc.sqlite')),
          if (accountKey.isNotEmpty) File(p.join(legacyDir.path, 'stc.sqlite')),
        ];
        for (final candidate in candidates) {
          if (await candidate.exists()) {
            await candidate.rename(file.path);
            break;
          }
        }
      }

      return NativeDatabase.createInBackground(file);
    });
  }
}
