import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Resolves the sqlite file path for [accountKey], migrating an existing
/// file into place if one is found under an older location.
///
/// Not [getApplicationDocumentsDirectory()]: on Linux that resolves to the
/// user's actual, visible ~/Documents folder (it's an XDG user directory
/// there, unlike the private per-app sandbox it is on iOS/Android/macOS) -
/// so stc*.sqlite files were showing up directly in the user's Documents.
/// getApplicationSupportDirectory is the private, app-only location
/// (`~/.local/share/<app>` on Linux) every platform actually intends for this
/// kind of data.
Future<String> resolveDatabasePath(String accountKey) async {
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

  return file.path;
}
