import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks every network-touching sync/pull operation currently in flight,
/// so [AuthRepository.logout] (and the refresh-failure path in
/// api_client.dart) can wait for them to finish before actually ending the
/// session.
///
/// Why this matters: every sync/pull's outbound HTTP request goes through
/// the one shared [Dio] instance (see api_client.dart's apiClientProvider),
/// whose AuthInterceptor always attaches whichever token is in secure
/// storage *at the moment the request is sent* - not whichever token was
/// current when the sync started. Without this gate, a sync still running
/// when the user logs out and a *different* account logs back in on the
/// same device could send its request after that second login completes,
/// carrying the new account's Bearer token - silently pushing the first
/// account's locally-queued edit into the second account's data. See
/// [SyncEngine.drainOutbox]/[SyncEngine.pull] (the operations tracked
/// through here) and `AuthRepository.logout`'s `waitForIdle` call.
class SyncGate {
  final _inFlight = <Future<void>>{};

  /// Runs [operation], tracked until it completes (success or failure).
  /// Callers that never call [waitForIdle] on this instance (most tests
  /// construct their own private [SyncGate], or none at all - see
  /// [SyncEngine]'s optional `syncGate` param) are unaffected either way.
  Future<T> track<T>(Future<T> Function() operation) {
    final result = operation();
    final tracked = result.then<void>((_) {}, onError: (_) {});
    _inFlight.add(tracked);
    tracked.whenComplete(() => _inFlight.remove(tracked));
    return result;
  }

  /// Waits for every currently-tracked operation to finish, bounded by
  /// [timeout] so a single stuck request can't block logout forever - a
  /// timeout here just means that one lagging request keeps the (already
  /// narrow) cross-account race window open a little longer, not that
  /// logout hangs indefinitely.
  Future<void> waitForIdle({Duration timeout = const Duration(seconds: 5)}) async {
    if (_inFlight.isEmpty) return;
    try {
      await Future.wait(_inFlight.toList()).timeout(timeout);
    } on TimeoutException {
      // See docstring above.
    }
  }
}

/// Deliberately not invalidated on auth change (unlike every provider in
/// router.dart's _invalidateUserScopedProviders) - it needs to survive
/// exactly across that boundary to do its job.
final syncGateProvider = Provider<SyncGate>((ref) => SyncGate());
