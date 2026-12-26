import '../local/db/app_database.dart';

sealed class SyncPushResult {}

class SyncPushSuccess extends SyncPushResult {
  SyncPushSuccess({required this.serverId, required this.newVersion});
  final int serverId;
  final int newVersion;
}

class SyncPushConflict extends SyncPushResult {
  SyncPushConflict({required this.currentVersion, required this.currentPayloadJson});
  final int currentVersion;
  final String currentPayloadJson;
}

class SyncPushFailure extends SyncPushResult {
  SyncPushFailure(this.message);
  final String message;
}

/// Pushes one queued outbox entry to the backend for a specific resource
/// type. Implementations live with the feature that owns the resource
/// (e.g. Items) - SyncEngine itself never imports a concrete handler,
/// only this interface, via [SyncEngine.registerHandler].
abstract class SyncHandler {
  Future<SyncPushResult> push(SyncOutboxEntry entry);
}

typedef IdRemapHandler = Future<void> Function(int oldLocalId, int newServerId);

/// Fetches every remote row (raw JSON) for one resource type, for
/// whichever backend "database" is currently active - the owning
/// feature's implementation is responsible for calling its own *Api and
/// scoping to the active database.
abstract class PullHandler {
  Future<List<Map<String, dynamic>>> fetchAll();
}

/// Upserts a batch of remote rows into local storage. Deliberately
/// resource-shaped (not generic) - see this plan's Task 5 for why a truly
/// generic merge isn't worth building for one consumer.
typedef MergeHandler = Future<void> Function(List<Map<String, dynamic>> remoteRows);
