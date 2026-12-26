/// Web implementation of [readTabScoped]/[writeTabScoped], backed by
/// `sessionStorage`.
///
/// sessionStorage, emphatically NOT localStorage. localStorage is shared
/// across every tab on an origin, so using it here would recreate the
/// per-user-shared-state bug this whole mechanism exists to fix, one layer
/// further out. sessionStorage is scoped to the tab and survives a reload,
/// which is exactly the lifetime a tab's database selection wants.
library;

import 'package:web/web.dart' as web;

/// Returns null rather than throwing when storage is unavailable.
/// Browsers can and do refuse: private windows with site data blocked,
/// and any context where the accessor itself throws on access. A tab that
/// cannot remember its selection falls back to the account default, which
/// is the same behaviour as a brand new tab.
String? readTabScoped(String key) {
  try {
    return web.window.sessionStorage.getItem(key);
  } catch (_) {
    return null;
  }
}

void writeTabScoped(String key, String? value) {
  try {
    if (value == null) {
      web.window.sessionStorage.removeItem(key);
    } else {
      web.window.sessionStorage.setItem(key, value);
    }
  } catch (_) {
    // Losing the ability to remember is not worth failing a database
    // switch over: the switch itself has already happened in memory.
  }
}
