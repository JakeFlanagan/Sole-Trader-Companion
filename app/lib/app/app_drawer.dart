import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/remote/selected_database.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/conflicts_repository.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Drawer(
      child: SafeArea(child: _AppNavList(closeBeforeAction: true)),
    );
  }
}

/// The same navigation list as [AppDrawer], but as an always-visible fixed
/// width panel with no open/close chrome - used by `AppScaffold` once the
/// window is wide enough (see `Breakpoints.sidebar`) that a
/// hamburger-triggered drawer would read as a mobile pattern rather than a
/// desktop one.
class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color:
          Theme.of(context).drawerTheme.backgroundColor ??
          Theme.of(context).colorScheme.surface,
      child: SizedBox(
        width: 260,
        child: SafeArea(
          right: false,
          child: _AppNavList(closeBeforeAction: false),
        ),
      ),
    );
  }
}

class _AppNavList extends ConsumerWidget {
  const _AppNavList({required this.closeBeforeAction});

  /// True inside [AppDrawer], where opening the drawer adds a local-history
  /// entry to the enclosing route - `Navigator.pop` closes that entry
  /// (dismissing the drawer) without touching the route underneath, which is
  /// exactly what's wanted before `context.go`-ing elsewhere. False inside
  /// [AppSidebar], which has no such entry to pop; popping there would pop
  /// the actual page route instead.
  final bool closeBeforeAction;

  void _go(BuildContext context, String path) {
    if (closeBeforeAction) Navigator.of(context).pop();
    context.go(path);
  }

  void _logout(BuildContext context, WidgetRef ref) {
    if (closeBeforeAction) Navigator.of(context).pop();
    ref.read(authRepositoryProvider.notifier).logout();
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text("You'll need to sign in again to continue."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('drawer-logout-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    _logout(context, ref);
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _destination(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required String label,
    required String path,
    required String currentLocation,
    Widget? trailing,
  }) {
    return ListTile(
      key: key,
      leading: Icon(icon),
      title: Text(label),
      trailing: trailing,
      selected: currentLocation == path,
      onTap: () => _go(context, path),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This TAB's database, not the server's .active_db marker. The two
    // differ whenever this tab has made its own choice, which is the whole
    // point of per-tab selection - and showing the marker meant the drawer
    // could name one database while every screen under it read another.
    final currentDatabase = ref.watch(effectiveDatabaseProvider);
    final currentLocation = GoRouterState.of(context).matchedLocation;
    final conflictCount = ref.watch(conflictsListProvider).value?.length ?? 0;
    final authState = ref.watch(authRepositoryProvider).value;
    final username = authState is AuthStateAuthenticated ? authState.username : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (username != null) ...[
                Text('Welcome, $username', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
              ],
              Text(
                currentDatabase.isNotEmpty
                    ? 'Active DB: $currentDatabase'
                    : 'No database selected',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _sectionLabel('OVERVIEW'),
              _destination(
                context,
                key: const Key('drawer-dashboard'),
                icon: Icons.dashboard_outlined,
                label: 'Dashboard',
                path: '/',
                currentLocation: currentLocation,
              ),
              _destination(
                context,
                key: const Key('drawer-tax'),
                icon: Icons.receipt_long_outlined,
                label: 'Tax',
                path: '/tax',
                currentLocation: currentLocation,
              ),
              _destination(
                context,
                key: const Key('drawer-platforms'),
                icon: Icons.storefront_outlined,
                label: 'Platforms',
                path: '/platforms',
                currentLocation: currentLocation,
              ),
              _sectionLabel('INVENTORY'),
              _destination(
                context,
                key: const Key('drawer-stock'),
                icon: Icons.inventory_2_outlined,
                label: 'Stock',
                path: '/items',
                currentLocation: currentLocation,
              ),
              _destination(
                context,
                key: const Key('drawer-expenses'),
                icon: Icons.account_balance_wallet_outlined,
                label: 'Expenses',
                path: '/expenses',
                currentLocation: currentLocation,
              ),
              _destination(
                context,
                key: const Key('drawer-calculator'),
                icon: Icons.calculate_outlined,
                label: 'Calculator',
                path: '/calculator',
                currentLocation: currentLocation,
              ),
              _sectionLabel('SYSTEM'),
              _destination(
                context,
                key: const Key('drawer-conflicts'),
                icon: Icons.sync_problem_outlined,
                label: 'Conflicts',
                path: '/conflicts',
                currentLocation: currentLocation,
                trailing: conflictCount > 0
                    ? Badge(
                        key: const Key('drawer-conflicts-badge'),
                        label: Text('$conflictCount'),
                      )
                    : null,
              ),
              _destination(
                context,
                key: const Key('drawer-databases'),
                icon: Icons.storage_outlined,
                label: 'Databases',
                path: '/databases',
                currentLocation: currentLocation,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                key: const Key('drawer-settings'),
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Settings',
                color: currentLocation == '/settings'
                    ? Theme.of(context).colorScheme.primary
                    : null,
                onPressed: () => _go(context, '/settings'),
              ),
              IconButton(
                key: const Key('drawer-logout'),
                icon: const Icon(Icons.logout_outlined),
                tooltip: 'Log out',
                onPressed: () => _confirmLogout(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
