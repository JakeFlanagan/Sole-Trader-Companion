/// Per-tab key/value storage, where the platform has such a concept.
///
/// On web this is `sessionStorage`; everywhere else it is a no-op, because
/// a desktop launch is already its own process and needs no storage to be
/// scoped to exactly the thing a browser tab is. Callers do not need to
/// know which they have, and must treat a read returning null as "nothing
/// remembered" rather than an error.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tab_scoped_storage_stub.dart'
    if (dart.library.js_interop) 'tab_scoped_storage_web.dart' as impl;

/// Injectable wrapper around the platform functions, so a test can
/// substitute one without needing a browser. Nothing else about it is
/// interesting: the real implementation is two calls into sessionStorage.
class TabScopedStorage {
  const TabScopedStorage();

  String? read(String key) => impl.readTabScoped(key);

  void write(String key, String? value) => impl.writeTabScoped(key, value);
}

final tabScopedStorageProvider = Provider<TabScopedStorage>((ref) => const TabScopedStorage());
