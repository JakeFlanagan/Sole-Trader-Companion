/// Typed views of what `/api/v1/admin/*` returns.
///
/// Every field is parsed defensively (`_asInt`, `_asString`) rather than
/// cast straight out of the map. The backend hands back numbers that
/// arrive as `int` today, but a byte count large enough to come back as a
/// double, or a null where a timestamp could not be read (a file pruned
/// mid-listing - see `system_info._mtime`), must render as "unknown" on a
/// storage screen rather than crash the one console an operator opens when
/// something is already going wrong.
library;

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

String _asString(Object? value, [String fallback = '']) {
  return value is String ? value : fallback;
}

bool _asBool(Object? value) => value == true;

class AdminUser {
  const AdminUser({
    required this.id,
    required this.username,
    required this.role,
    required this.disabled,
    required this.createdAt,
    required this.email,
    required this.sessions,
  });

  final int id;
  final String username;
  final String role;
  final bool disabled;
  final String createdAt;
  final String? email;

  /// Live refresh tokens: one signed-in client each.
  final int sessions;

  bool get isAdmin => role == 'admin';

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: _asInt(json['id']),
      username: _asString(json['username']),
      role: _asString(json['role'], 'user'),
      disabled: _asBool(json['disabled']),
      createdAt: _asString(json['created_at']),
      email: json['email'] is String ? json['email'] as String : null,
      sessions: _asInt(json['sessions']),
    );
  }
}

class Lockout {
  const Lockout({required this.username, required this.lockedUntil});

  final String username;
  final String lockedUntil;

  factory Lockout.fromJson(Map<String, dynamic> json) {
    return Lockout(
      username: _asString(json['username']),
      lockedUntil: _asString(json['locked_until']),
    );
  }
}

class RuntimeInfo {
  const RuntimeInfo({
    required this.buildSha,
    required this.workerPid,
    required this.workerUptimeSeconds,
    required this.pythonVersion,
    required this.flaskVersion,
    required this.sqliteVersion,
    required this.platform,
    required this.workersConfigured,
    required this.dataDir,
  });

  /// The commit the running image was built from, or "unknown" for a
  /// backend running from a checkout rather than a container.
  final String buildSha;
  final int workerPid;

  /// Age of the gunicorn worker that answered, not of the deployment -
  /// several workers run, and each has its own start time.
  final int workerUptimeSeconds;
  final String pythonVersion;
  final String flaskVersion;
  final String sqliteVersion;
  final String platform;
  final String workersConfigured;
  final String dataDir;

  factory RuntimeInfo.fromJson(Map<String, dynamic> json) {
    return RuntimeInfo(
      buildSha: _asString(json['build_sha'], 'unknown'),
      workerPid: _asInt(json['worker_pid']),
      workerUptimeSeconds: _asInt(json['worker_uptime_seconds']),
      pythonVersion: _asString(json['python_version'], 'unknown'),
      flaskVersion: _asString(json['flask_version'], 'unknown'),
      sqliteVersion: _asString(json['sqlite_version'], 'unknown'),
      platform: _asString(json['platform'], 'unknown'),
      workersConfigured: _asString(json['workers_configured'], 'unknown'),
      dataDir: _asString(json['data_dir'], 'unknown'),
    );
  }
}

class DiskInfo {
  const DiskInfo({
    required this.filesystemTotalBytes,
    required this.filesystemUsedBytes,
    required this.filesystemFreeBytes,
    required this.dataDirBytes,
    required this.databasesDirBytes,
    required this.authDbBytes,
  });

  final int filesystemTotalBytes;
  final int filesystemUsedBytes;
  final int filesystemFreeBytes;
  final int dataDirBytes;
  final int databasesDirBytes;
  final int authDbBytes;

  /// Fraction of the whole filesystem in use, 0-1. The app's own data is
  /// usually a rounding error next to this, which is the point of showing
  /// both: "STC is using 40MB" says nothing about whether the box is
  /// about to run out of room.
  double get filesystemUsedFraction {
    if (filesystemTotalBytes <= 0) return 0;
    return filesystemUsedBytes / filesystemTotalBytes;
  }

  factory DiskInfo.fromJson(Map<String, dynamic> json) {
    return DiskInfo(
      filesystemTotalBytes: _asInt(json['filesystem_total_bytes']),
      filesystemUsedBytes: _asInt(json['filesystem_used_bytes']),
      filesystemFreeBytes: _asInt(json['filesystem_free_bytes']),
      dataDirBytes: _asInt(json['data_dir_bytes']),
      databasesDirBytes: _asInt(json['databases_dir_bytes']),
      authDbBytes: _asInt(json['auth_db_bytes']),
    );
  }
}

class ConfigInfo {
  const ConfigInfo({
    required this.allowedOrigins,
    required this.appBaseUrl,
    required this.adminUsername,
    required this.jwtExpiryMinutes,
    required this.refreshExpiryDays,
    required this.passwordResetExpiryMinutes,
    required this.maxBackupsPerDb,
    required this.logLevel,
    required this.trustedProxyHops,
    required this.redisConfigured,
    required this.smtpConfigured,
    required this.sentryConfigured,
  });

  final List<String> allowedOrigins;
  final String appBaseUrl;
  final String adminUsername;
  final int jwtExpiryMinutes;
  final int refreshExpiryDays;
  final int passwordResetExpiryMinutes;
  final int maxBackupsPerDb;
  final String logLevel;
  final int trustedProxyHops;

  /// Presence, never the value - the backend deliberately reports these
  /// as booleans (see `system_info.config_summary`), because the same
  /// settings.cfg holds the JWT signing key.
  final bool redisConfigured;
  final bool smtpConfigured;
  final bool sentryConfigured;

  factory ConfigInfo.fromJson(Map<String, dynamic> json) {
    final origins = json['allowed_origins'];
    return ConfigInfo(
      allowedOrigins: origins is List ? origins.map((o) => _asString(o)).toList() : const [],
      appBaseUrl: _asString(json['app_base_url']),
      adminUsername: _asString(json['admin_username']),
      jwtExpiryMinutes: _asInt(json['jwt_expiry_minutes']),
      refreshExpiryDays: _asInt(json['refresh_expiry_days']),
      passwordResetExpiryMinutes: _asInt(json['password_reset_expiry_minutes']),
      maxBackupsPerDb: _asInt(json['max_backups_per_db']),
      logLevel: _asString(json['log_level']),
      trustedProxyHops: _asInt(json['trusted_proxy_hops']),
      redisConfigured: _asBool(json['redis_configured']),
      smtpConfigured: _asBool(json['smtp_configured']),
      sentryConfigured: _asBool(json['sentry_configured']),
    );
  }
}

class AccountStats {
  const AccountStats({
    required this.users,
    required this.disabledUsers,
    required this.admins,
    required this.activeSessions,
    required this.lockouts,
  });

  final int users;
  final int disabledUsers;
  final int admins;
  final int activeSessions;
  final int lockouts;

  factory AccountStats.fromJson(Map<String, dynamic> json) {
    return AccountStats(
      users: _asInt(json['users']),
      disabledUsers: _asInt(json['disabled_users']),
      admins: _asInt(json['admins']),
      activeSessions: _asInt(json['active_sessions']),
      lockouts: _asInt(json['lockouts']),
    );
  }
}

class SystemSnapshot {
  const SystemSnapshot({
    required this.runtime,
    required this.disk,
    required this.config,
    required this.accounts,
  });

  final RuntimeInfo runtime;
  final DiskInfo disk;
  final ConfigInfo config;
  final AccountStats accounts;

  factory SystemSnapshot.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> section(String key) {
      final value = json[key];
      return value is Map<String, dynamic> ? value : const {};
    }

    return SystemSnapshot(
      runtime: RuntimeInfo.fromJson(section('runtime')),
      disk: DiskInfo.fromJson(section('disk')),
      config: ConfigInfo.fromJson(section('config')),
      accounts: AccountStats.fromJson(section('accounts')),
    );
  }
}

class StoredDatabase {
  const StoredDatabase({
    required this.name,
    required this.sizeBytes,
    required this.modified,
    required this.active,
    required this.backupCount,
    required this.backupBytes,
    required this.latestBackup,
  });

  final String name;
  final int sizeBytes;
  final String? modified;

  /// The one this account's requests fall back to when a client sends no
  /// `X-STC-Database` header.
  final bool active;
  final int backupCount;
  final int backupBytes;
  final String? latestBackup;

  factory StoredDatabase.fromJson(Map<String, dynamic> json) {
    return StoredDatabase(
      name: _asString(json['name']),
      sizeBytes: _asInt(json['size_bytes']),
      modified: json['modified'] is String ? json['modified'] as String : null,
      active: _asBool(json['active']),
      backupCount: _asInt(json['backup_count']),
      backupBytes: _asInt(json['backup_bytes']),
      latestBackup: json['latest_backup'] is String ? json['latest_backup'] as String : null,
    );
  }
}

class StorageAccount {
  const StorageAccount({
    required this.id,
    required this.username,
    required this.disabled,
    required this.databases,
    required this.backupCount,
    required this.backupBytes,
    required this.totalBytes,
  });

  final int id;
  final String username;
  final bool disabled;
  final List<StoredDatabase> databases;
  final int backupCount;
  final int backupBytes;
  final int totalBytes;

  factory StorageAccount.fromJson(Map<String, dynamic> json) {
    final databases = json['databases'];
    return StorageAccount(
      id: _asInt(json['id']),
      username: _asString(json['username']),
      disabled: _asBool(json['disabled']),
      databases: databases is List
          ? databases
              .whereType<Map<String, dynamic>>()
              .map(StoredDatabase.fromJson)
              .toList()
          : const [],
      backupCount: _asInt(json['backup_count']),
      backupBytes: _asInt(json['backup_bytes']),
      totalBytes: _asInt(json['total_bytes']),
    );
  }
}

/// A data directory whose account no longer exists. Deleting an account
/// never deletes its files (see the backend's `auth_db.delete_user`), so
/// these accumulate until somebody clears them - and this screen is the
/// only place they are visible without an ssh session.
class OrphanDirectory {
  const OrphanDirectory({
    required this.userId,
    required this.databaseCount,
    required this.totalBytes,
    required this.modified,
  });

  final int userId;
  final int databaseCount;
  final int totalBytes;
  final String? modified;

  factory OrphanDirectory.fromJson(Map<String, dynamic> json) {
    return OrphanDirectory(
      userId: _asInt(json['user_id']),
      databaseCount: _asInt(json['database_count']),
      totalBytes: _asInt(json['total_bytes']),
      modified: json['modified'] is String ? json['modified'] as String : null,
    );
  }
}

/// A flat `databases/*.db` file from before per-user isolation shipped.
/// Unreachable through the API, still taking up disk.
class LegacyFile {
  const LegacyFile({required this.name, required this.sizeBytes, required this.modified});

  final String name;
  final int sizeBytes;
  final String? modified;

  factory LegacyFile.fromJson(Map<String, dynamic> json) {
    return LegacyFile(
      name: _asString(json['name']),
      sizeBytes: _asInt(json['size_bytes']),
      modified: json['modified'] is String ? json['modified'] as String : null,
    );
  }
}

class StorageTotals {
  const StorageTotals({
    required this.databaseCount,
    required this.databaseBytes,
    required this.backupCount,
    required this.backupBytes,
    required this.orphanBytes,
  });

  final int databaseCount;
  final int databaseBytes;
  final int backupCount;
  final int backupBytes;
  final int orphanBytes;

  factory StorageTotals.fromJson(Map<String, dynamic> json) {
    return StorageTotals(
      databaseCount: _asInt(json['database_count']),
      databaseBytes: _asInt(json['database_bytes']),
      backupCount: _asInt(json['backup_count']),
      backupBytes: _asInt(json['backup_bytes']),
      orphanBytes: _asInt(json['orphan_bytes']),
    );
  }
}

class StorageInventory {
  const StorageInventory({
    required this.accounts,
    required this.orphans,
    required this.legacyFiles,
    required this.totals,
  });

  final List<StorageAccount> accounts;
  final List<OrphanDirectory> orphans;
  final List<LegacyFile> legacyFiles;
  final StorageTotals totals;

  factory StorageInventory.fromJson(Map<String, dynamic> json) {
    List<T> parse<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      final value = json[key];
      if (value is! List) return const [];
      return value.whereType<Map<String, dynamic>>().map(fromJson).toList();
    }

    final totals = json['totals'];
    return StorageInventory(
      accounts: parse('accounts', StorageAccount.fromJson),
      orphans: parse('orphans', OrphanDirectory.fromJson),
      legacyFiles: parse('legacy_files', LegacyFile.fromJson),
      totals: StorageTotals.fromJson(totals is Map<String, dynamic> ? totals : const {}),
    );
  }
}

/// What a deleted account left behind, returned by the delete call itself
/// so the console can offer to clean it up in the same breath.
class DeletedAccount {
  const DeletedAccount({
    required this.username,
    required this.orphanedBytes,
    required this.orphanedDatabases,
  });

  final String username;
  final int orphanedBytes;
  final int orphanedDatabases;

  factory DeletedAccount.fromJson(Map<String, dynamic> json) {
    return DeletedAccount(
      username: _asString(json['username']),
      orphanedBytes: _asInt(json['orphaned_bytes']),
      orphanedDatabases: _asInt(json['orphaned_databases']),
    );
  }
}
