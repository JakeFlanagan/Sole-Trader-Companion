/// Never called on web: [driftDatabase] only invokes `databasePath` (which
/// wraps [resolveDatabasePath]) from its native connection branch.
Future<String> resolveDatabasePath(String accountKey) {
  throw UnsupportedError('resolveDatabasePath is not available on the web.');
}
