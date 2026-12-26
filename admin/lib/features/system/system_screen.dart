import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/admin_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/theme.dart';
import '../../app/widgets/async_section.dart';
import '../../app/widgets/panel_card.dart';
import '../../data/remote/admin_models.dart';
import '../../data/repositories/admin_repository.dart';

/// What is running, on what, and how it is configured.
///
/// Every value here is read-only, and that is not a stage this screen is
/// at on the way to something better. The backend's settings live in a
/// settings.cfg holding the JWT signing key and the database encryption
/// key next to the log level; the API deliberately reports the secret ones
/// as a yes/no and offers no way to write any of them. Changing
/// configuration is a deploy, not a button.
class SystemScreen extends ConsumerWidget {
  const SystemScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final system = ref.watch(systemRepositoryProvider);

    return AdminScaffold(
      title: 'Backend',
      actions: [
        IconButton(
          key: const Key('system-refresh'),
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh',
          onPressed: () => ref.read(systemRepositoryProvider.notifier).refresh(),
        ),
      ],
      body: AsyncSection<SystemSnapshot>(
        value: system,
        onRetry: () => ref.read(systemRepositoryProvider.notifier).refresh(),
        builder: (context, snapshot) {
          final runtime = snapshot.runtime;
          final disk = snapshot.disk;
          final config = snapshot.config;

          return ListView(
            key: const Key('system-list'),
            padding: const EdgeInsets.all(14),
            children: [
              PanelCard(
                title: 'Runtime',
                child: _Rows(rows: [
                  ('Build', runtime.buildSha),
                  ('Worker uptime', formatDuration(runtime.workerUptimeSeconds)),
                  ('Worker PID', '${runtime.workerPid}'),
                  ('Workers configured', runtime.workersConfigured),
                  ('Python', runtime.pythonVersion),
                  ('Flask', runtime.flaskVersion),
                  ('SQLite', runtime.sqliteVersion),
                  ('Platform', runtime.platform),
                  ('Data directory', runtime.dataDir),
                ]),
              ),
              const SizedBox(height: 14),
              PanelCard(
                title: 'Disk',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DiskBar(disk: disk),
                    const SizedBox(height: 12),
                    _Rows(rows: [
                      ('Filesystem', '${formatBytes(disk.filesystemUsedBytes)} used of '
                          '${formatBytes(disk.filesystemTotalBytes)}'),
                      ('Free', formatBytes(disk.filesystemFreeBytes)),
                      ('STC data directory', formatBytes(disk.dataDirBytes)),
                      ('User databases', formatBytes(disk.databasesDirBytes)),
                      ('Account database', formatBytes(disk.authDbBytes)),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PanelCard(
                title: 'Configuration',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Rows(rows: [
                      ('Admin username', config.adminUsername),
                      ('App base URL', config.appBaseUrl),
                      ('Access token life', '${config.jwtExpiryMinutes} minutes'),
                      ('Refresh token life', '${config.refreshExpiryDays} days'),
                      ('Reset link life', '${config.passwordResetExpiryMinutes} minutes'),
                      ('Backups kept per database', '${config.maxBackupsPerDb}'),
                      ('Log level', config.logLevel),
                      ('Trusted proxy hops', '${config.trustedProxyHops}'),
                    ]),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _ConfiguredChip(
                          label: 'Redis',
                          configured: config.redisConfigured,
                          missingMeans: 'rate limits are per-worker',
                        ),
                        _ConfiguredChip(
                          label: 'SMTP',
                          configured: config.smtpConfigured,
                          missingMeans: 'email password reset does nothing',
                        ),
                        _ConfiguredChip(
                          label: 'Sentry',
                          configured: config.sentryConfigured,
                          missingMeans: 'no error reporting',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PanelCard(
                title: 'Allowed origins',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Browsers may call this API from these origins only. This '
                      'console has to be on the list, or every screen here fails '
                      'as a CORS error that looks exactly like the backend being '
                      'down.',
                      style: TextStyle(fontSize: 12, color: appColorsOf(context).t2),
                    ),
                    const SizedBox(height: 8),
                    for (final origin in config.allowedOrigins)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: SelectableText(origin, style: const TextStyle(fontSize: 13)),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 180,
                  child: Text(label, style: TextStyle(color: colors.t3)),
                ),
                Expanded(child: SelectableText(value)),
              ],
            ),
          ),
      ],
    );
  }
}

class _DiskBar extends StatelessWidget {
  const _DiskBar({required this.disk});

  final DiskInfo disk;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final used = disk.filesystemUsedFraction;
    final barColor = used > 0.9
        ? colors.red
        : used > 0.8
            ? colors.amber
            : colors.green;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            key: const Key('disk-bar'),
            value: used,
            minHeight: 8,
            backgroundColor: colors.bg3,
            color: barColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${(used * 100).toStringAsFixed(0)}% of the filesystem in use',
          style: TextStyle(fontSize: 12, color: colors.t3),
        ),
      ],
    );
  }
}

class _ConfiguredChip extends StatelessWidget {
  const _ConfiguredChip({
    required this.label,
    required this.configured,
    required this.missingMeans,
  });

  final String label;
  final bool configured;

  /// What its absence actually costs, shown inline rather than as a
  /// tooltip - "SMTP: not configured" means nothing to someone who has
  /// not read the backend's README.
  final String missingMeans;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final color = configured ? colors.green : colors.amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(configured ? Icons.check_circle_outline : Icons.warning_amber_outlined,
              size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            configured ? '$label configured' : '$label not configured - $missingMeans',
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
