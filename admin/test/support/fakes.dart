import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stc_admin_flutter/app/app.dart';
import 'package:stc_admin_flutter/data/local/token_storage.dart';
import 'package:stc_admin_flutter/data/remote/admin_api.dart';
import 'package:stc_admin_flutter/data/remote/admin_models.dart';
import 'package:stc_admin_flutter/data/remote/api_exception.dart';
import 'package:stc_admin_flutter/data/remote/auth_api.dart';
import 'package:stc_admin_flutter/data/repositories/auth_repository.dart';

/// An unsigned token with the claims a real one carries. Valid input for
/// everything in this app that reads a JWT, because none of it verifies a
/// signature (see `jwt.dart`) - which is exactly the property these tests
/// need to pin down.
String fakeJwt({String role = 'admin', String username = 'admin', int userId = 1}) {
  String segment(Map<String, dynamic> claims) =>
      base64Url.encode(utf8.encode(jsonEncode(claims))).replaceAll('=', '');
  final header = segment({'alg': 'HS256', 'typ': 'JWT'});
  final payload = segment({'user_id': userId, 'username': username, 'role': role});
  return '$header.$payload.not-a-real-signature';
}

class FakeTokenStorage implements TokenStorage {
  FakeTokenStorage({this.accessToken, this.refreshToken});

  String? accessToken;
  String? refreshToken;
  int clears = 0;

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> clear() async {
    clears++;
    accessToken = null;
    refreshToken = null;
  }
}

class FakeAuthApi implements AuthApi {
  FakeAuthApi({this.loginRole = 'admin', this.refreshRole = 'admin'});

  String loginRole;
  String refreshRole;
  final List<String> loggedOutTokens = [];
  ApiException? loginError;

  @override
  Future<TokenPair> login({required String username, required String password}) async {
    if (loginError != null) throw loginError!;
    return TokenPair(
      accessToken: fakeJwt(role: loginRole, username: username, userId: 7),
      refreshToken: 'refresh-for-$username',
    );
  }

  @override
  Future<TokenPair> refresh({required String refreshToken}) async {
    return TokenPair(accessToken: fakeJwt(role: refreshRole), refreshToken: 'refreshed');
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    loggedOutTokens.add(refreshToken);
  }
}

/// Records what was called on it and answers from mutable in-memory lists,
/// so a test can assert both "the screen asked for the right thing" and
/// "the screen showed what came back".
class FakeAdminApi implements AdminApi {
  FakeAdminApi({
    List<AdminUser>? users,
    List<Lockout>? lockouts,
    SystemSnapshot? system,
    StorageInventory? storage,
  })  : users = users ?? [sampleUser()],
        lockouts = lockouts ?? [],
        systemSnapshot = system ?? sampleSystem(),
        storageInventory = storage ?? sampleStorage();

  List<AdminUser> users;
  List<Lockout> lockouts;
  SystemSnapshot systemSnapshot;
  StorageInventory storageInventory;

  final List<String> calls = [];

  /// When set, every call fails with it - the shape of a backend that is
  /// down or refusing this account, rather than one request unluckily
  /// failing.
  Object? failEverythingWith;

  void _record(String call) {
    calls.add(call);
    if (failEverythingWith != null) throw failEverythingWith!;
  }

  @override
  Future<List<AdminUser>> listUsers() async {
    _record('listUsers');
    return users;
  }

  @override
  Future<void> setUserDisabled({required int userId, required bool disabled}) async {
    _record('setUserDisabled:$userId:$disabled');
  }

  @override
  Future<DeletedAccount> deleteUser(int userId) async {
    _record('deleteUser:$userId');
    final user = users.firstWhere((u) => u.id == userId);
    users = users.where((u) => u.id != userId).toList();
    return DeletedAccount(username: user.username, orphanedBytes: 0, orphanedDatabases: 0);
  }

  @override
  Future<void> resetPassword({required int userId, required String newPassword}) async {
    _record('resetPassword:$userId:$newPassword');
  }

  @override
  Future<int> revokeSessions(int userId) async {
    _record('revokeSessions:$userId');
    return 2;
  }

  @override
  Future<List<Lockout>> listLockouts() async {
    _record('listLockouts');
    return lockouts;
  }

  @override
  Future<void> clearLockout(String username) async {
    _record('clearLockout:$username');
    lockouts = lockouts.where((l) => l.username != username).toList();
  }

  @override
  Future<SystemSnapshot> system() async {
    _record('system');
    return systemSnapshot;
  }

  @override
  Future<StorageInventory> storage() async {
    _record('storage');
    return storageInventory;
  }

  @override
  Future<String> backupDatabase({required int userId, required String name}) async {
    _record('backupDatabase:$userId:$name');
    return '2026-09-09_120000.db.enc';
  }

  @override
  Future<int> deleteOrphan(int userId) async {
    _record('deleteOrphan:$userId');
    storageInventory = StorageInventory(
      accounts: storageInventory.accounts,
      orphans: storageInventory.orphans.where((o) => o.userId != userId).toList(),
      legacyFiles: storageInventory.legacyFiles,
      totals: storageInventory.totals,
    );
    return 4096;
  }
}

AdminUser sampleUser({
  int id = 7,
  String username = 'admin',
  String role = 'admin',
  bool disabled = false,
  int sessions = 1,
  String? email,
}) {
  return AdminUser(
    id: id,
    username: username,
    role: role,
    disabled: disabled,
    createdAt: '2026-01-02 03:04:05',
    email: email,
    sessions: sessions,
  );
}

SystemSnapshot sampleSystem({
  int users = 3,
  int disabledUsers = 0,
  int admins = 2,
  int lockouts = 0,
  bool smtp = true,
  bool redis = true,
}) {
  return SystemSnapshot.fromJson({
    'runtime': {
      'build_sha': 'abc1234',
      'worker_pid': 12,
      'worker_uptime_seconds': 3700,
      'python_version': '3.12.1',
      'flask_version': '3.0.0',
      'sqlite_version': '3.45.0',
      'platform': 'Linux-6.1',
      'workers_configured': '2',
      'data_dir': '/data',
    },
    'disk': {
      'filesystem_total_bytes': 1000,
      'filesystem_used_bytes': 400,
      'filesystem_free_bytes': 600,
      'data_dir_bytes': 200,
      'databases_dir_bytes': 150,
      'auth_db_bytes': 50,
    },
    'config': {
      'allowed_origins': ['https://admin.example.uk'],
      'app_base_url': 'https://app.example.uk',
      'admin_username': 'admin',
      'jwt_expiry_minutes': 60,
      'refresh_expiry_days': 30,
      'password_reset_expiry_minutes': 30,
      'max_backups_per_db': 30,
      'log_level': 'INFO',
      'trusted_proxy_hops': 1,
      'redis_configured': redis,
      'smtp_configured': smtp,
      'sentry_configured': false,
    },
    'accounts': {
      'users': users,
      'disabled_users': disabledUsers,
      'admins': admins,
      'active_sessions': 4,
      'lockouts': lockouts,
    },
  });
}

StorageInventory sampleStorage({List<Map<String, dynamic>> orphans = const []}) {
  return StorageInventory.fromJson({
    'accounts': [
      {
        'id': 7,
        'username': 'admin',
        'disabled': false,
        'databases': [
          {
            'name': 'books',
            'size_bytes': 2048,
            'modified': '2026-09-01 10:00:00',
            'active': true,
            'backup_count': 1,
            'backup_bytes': 1024,
            'latest_backup': '2026-09-01 11:00:00',
          },
        ],
        'backup_count': 1,
        'backup_bytes': 1024,
        'total_bytes': 3072,
      },
    ],
    'orphans': orphans,
    'legacy_files': const [],
    'totals': {
      'database_count': 1,
      'database_bytes': 2048,
      'backup_count': 1,
      'backup_bytes': 1024,
      'orphan_bytes': orphans.fold<int>(0, (sum, o) => sum + (o['total_bytes'] as int)),
    },
  });
}

/// Pumps the whole console, signed in as an admin unless told otherwise.
///
/// Deliberately the real app and the real router rather than a screen in
/// isolation: the navigation, the redirect and the screens are the thing
/// being tested together, and a screen hoisted out of its scaffold would
/// not catch a route that never renders.
Future<ProviderContainer> pumpConsole(
  WidgetTester tester, {
  required FakeAdminApi adminApi,
  FakeTokenStorage? tokenStorage,
  FakeAuthApi? authApi,
  Size size = const Size(1280, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final storage = tokenStorage ??
      FakeTokenStorage(accessToken: fakeJwt(userId: 7), refreshToken: 'stored-refresh');
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(storage),
      authApiProvider.overrideWithValue(authApi ?? FakeAuthApi()),
      adminApiProvider.overrideWithValue(adminApi),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const StcAdminApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

/// Taps a sidebar destination and waits for its screen.
Future<void> navigateTo(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(Key('nav-${label.toLowerCase()}')));
  await tester.pumpAndSettle();
}
