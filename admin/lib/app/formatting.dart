/// Number and date formatting for the console. No intl dependency: the
/// backend hands back plain 'YYYY-MM-DD HH:MM:SS' strings and byte counts,
/// and an admin panel is read by operators, not localised for shoppers.
library;

/// Bytes as a human-sized string. Binary units (1024), because everything
/// producing these numbers - `du`, `df`, SQLite page counts - uses them
/// too, and a storage screen that disagrees with `df` by 7% is a storage
/// screen nobody trusts.
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var value = bytes / 1024;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${units[unit]}';
}

/// A duration in seconds as the coarsest useful unit. "3d 4h" is what an
/// operator wants from an uptime figure; "276,481 seconds" is not.
String formatDuration(int seconds) {
  if (seconds < 60) return '${seconds}s';
  final minutes = seconds ~/ 60;
  if (minutes < 60) return '${minutes}m';
  final hours = minutes ~/ 60;
  if (hours < 24) return '${hours}h ${minutes % 60}m';
  return '${hours ~/ 24}d ${hours % 24}h';
}

/// Parse one of the backend's timestamps.
///
/// They come from SQLite's `datetime('now')` and Python's `strftime`, both
/// of which produce 'YYYY-MM-DD HH:MM:SS' with no timezone marker at all.
/// The auth ones (lockouts, token expiry) are UTC; appending the 'Z' is
/// what stops a lockout that ends in two minutes rendering as one that
/// ended an hour ago on a machine set to BST. Returns null rather than
/// throwing, since a null timestamp is a legitimate answer from the
/// storage endpoint (a file pruned mid-listing).
DateTime? parseUtcTimestamp(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw.endsWith('Z') ? raw : '${raw.replaceFirst(' ', 'T')}Z');
}

/// "in 4m", "in 2h 10m", or "expired" for a lockout whose moment has
/// already passed but whose row has not been pruned yet.
String formatTimeUntil(DateTime? moment, {DateTime? now}) {
  if (moment == null) return 'unknown';
  final remaining = moment.difference(now ?? DateTime.now().toUtc());
  if (remaining.isNegative) return 'expired';
  return 'in ${formatDuration(remaining.inSeconds)}';
}

/// The backend's timestamps rendered in local time, or an em-space
/// placeholder when there is nothing to show.
String formatTimestamp(String? raw) {
  final parsed = parseUtcTimestamp(raw);
  if (parsed == null) return '-';
  final local = parsed.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)} '
      '${two(local.hour)}:${two(local.minute)}';
}

/// A count with its noun, pluralised the boring way. Saves every screen
/// hand-writing `${n} database${n == 1 ? '' : 's'}`.
String plural(int count, String singular, [String? pluralForm]) {
  return '$count ${count == 1 ? singular : (pluralForm ?? '${singular}s')}';
}
