import 'package:flutter_test/flutter_test.dart';
import 'package:stc_admin_flutter/data/remote/admin_models.dart';

void main() {
  test('parses a user row as the backend actually sends it', () {
    final user = AdminUser.fromJson({
      'id': 3,
      'username': 'sam',
      'role': 'user',
      'disabled': false,
      'created_at': '2026-02-03 04:05:06',
      'email': null,
      'sessions': 2,
    });
    expect(user.username, 'sam');
    expect(user.isAdmin, isFalse);
    expect(user.email, isNull);
    expect(user.sessions, 2);
  });

  test('a truncated or unfamiliar payload degrades instead of throwing', () {
    // This console is opened when something is already wrong, which is
    // exactly when a half-written response is most likely. Rendering
    // zeroes beats a red screen with a cast error on it.
    final user = AdminUser.fromJson(const {});
    expect(user.id, 0);
    expect(user.username, '');
    expect(user.role, 'user');
    expect(user.sessions, 0);

    final snapshot = SystemSnapshot.fromJson(const {});
    expect(snapshot.runtime.buildSha, 'unknown');
    expect(snapshot.accounts.users, 0);
    expect(snapshot.disk.filesystemUsedFraction, 0);

    final inventory = StorageInventory.fromJson(const {});
    expect(inventory.accounts, isEmpty);
    expect(inventory.orphans, isEmpty);
    expect(inventory.totals.databaseCount, 0);
  });

  test('a byte count that arrives as a double still reads as bytes', () {
    final disk = DiskInfo.fromJson({'filesystem_total_bytes': 1024.0, 'filesystem_used_bytes': 512.0});
    expect(disk.filesystemTotalBytes, 1024);
    expect(disk.filesystemUsedFraction, 0.5);
  });

  test('storage rows keep the fields the screen depends on', () {
    final inventory = StorageInventory.fromJson({
      'accounts': [
        {
          'id': 1,
          'username': 'sam',
          'disabled': true,
          'databases': [
            {'name': 'books', 'size_bytes': 10, 'active': true, 'backup_count': 2, 'backup_bytes': 20},
          ],
          'backup_count': 2,
          'backup_bytes': 20,
          'total_bytes': 30,
        },
      ],
      'orphans': [
        {'user_id': 9, 'database_count': 1, 'total_bytes': 99, 'modified': '2026-01-01 00:00:00'},
      ],
      'legacy_files': [
        {'name': 'old.db', 'size_bytes': 5, 'modified': null},
      ],
      'totals': {'database_count': 1, 'database_bytes': 10, 'backup_count': 2, 'backup_bytes': 20, 'orphan_bytes': 99},
    });

    expect(inventory.accounts.single.disabled, isTrue);
    expect(inventory.accounts.single.databases.single.active, isTrue);
    expect(inventory.orphans.single.userId, 9);
    expect(inventory.legacyFiles.single.modified, isNull);
    expect(inventory.totals.orphanBytes, 99);
  });
}
