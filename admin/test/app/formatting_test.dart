import 'package:flutter_test/flutter_test.dart';
import 'package:stc_admin_flutter/app/formatting.dart';

void main() {
  test('bytes use binary units, so the screen agrees with df', () {
    expect(formatBytes(512), '512 B');
    expect(formatBytes(1024), '1.0 KB');
    expect(formatBytes(1536), '1.5 KB');
    expect(formatBytes(1024 * 1024 * 3), '3.0 MB');
    // Three digits drop the decimal, so a tile's number cannot outgrow it.
    expect(formatBytes(1024 * 1024 * 512), '512 MB');
  });

  test('durations come out as the coarsest useful unit', () {
    expect(formatDuration(45), '45s');
    expect(formatDuration(90), '1m');
    expect(formatDuration(3700), '1h 1m');
    expect(formatDuration(90000), '1d 1h');
  });

  test('backend timestamps are read as UTC, not local time', () {
    // The backend writes 'YYYY-MM-DD HH:MM:SS' with no zone marker, and
    // means UTC. Reading it as local time is what would make a lockout
    // that ends in two minutes render as one that expired an hour ago.
    final parsed = parseUtcTimestamp('2026-09-09 12:00:00');
    expect(parsed, isNotNull);
    expect(parsed!.isUtc, isTrue);
    expect(parsed, DateTime.utc(2026, 9, 9, 12));
  });

  test('a lockout in the future counts down, one in the past reads expired', () {
    final now = DateTime.utc(2026, 9, 9, 12);
    expect(formatTimeUntil(DateTime.utc(2026, 9, 9, 12, 5), now: now), 'in 5m');
    expect(formatTimeUntil(DateTime.utc(2026, 9, 9, 11, 55), now: now), 'expired');
    expect(formatTimeUntil(null), 'unknown');
  });

  test('a missing timestamp renders as a dash rather than an exception', () {
    expect(formatTimestamp(null), '-');
    expect(formatTimestamp('nonsense'), '-');
  });

  test('plural picks the right noun', () {
    expect(plural(1, 'session'), '1 session');
    expect(plural(0, 'session'), '0 sessions');
    expect(plural(2, 'orphaned directory', 'orphaned directories'), '2 orphaned directories');
  });
}
