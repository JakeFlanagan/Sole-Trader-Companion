import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/admin_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../features/connection/connection_dialog.dart';
import 'theme.dart';
import 'widgets/dialogs.dart';

/// Below this width the navigation collapses into a drawer. Above it, the
/// sidebar is always visible - this console is opened on a laptop far more
/// often than a phone, and a permanent sidebar is what makes it read as
/// an operations tool rather than an app.
const double sidebarBreakpoint = 900;

class _Destination {
  const _Destination(this.label, this.icon, this.path, {this.section});

  final String label;
  final IconData icon;
  final String path;
  final String? section;
}

const _destinations = [
  _Destination('Overview', Icons.speed_outlined, '/', section: 'OVERVIEW'),
  _Destination('Users', Icons.people_outline, '/users', section: 'ACCOUNTS'),
  _Destination('Lockouts', Icons.lock_clock_outlined, '/lockouts'),
  _Destination('Storage', Icons.storage_outlined, '/storage', section: 'SYSTEM'),
  _Destination('Backend', Icons.dns_outlined, '/system'),
];

/// The frame every signed-in screen sits in: brand bar, navigation, and
/// the footer holding who you are signed in as, which backend you are
/// pointed at, and the way out.
class AdminScaffold extends StatelessWidget {
  const AdminScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= sidebarBreakpoint;
    final colors = appColorsOf(context);
    final appBar = AppBar(
      title: Row(
        children: [
          // The same SVG behind this console's favicon and installed-app
          // icon, so the thing in the tab strip and the thing in the app
          // bar cannot drift apart. Painted in the accent rather than left
          // as currentColor, because an AppBar's foreground is the plain
          // text colour and the mark is meant to carry the accent.
          SvgPicture.asset(
            'assets/brand/stc-mark.svg',
            height: 26,
            colorFilter: ColorFilter.mode(colors.accent, BlendMode.srcIn),
            // The wordmark beside it already says STC; announcing it twice
            // helps nobody.
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 9),
          Text(
            'STC',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: 1.5, color: colors.accent),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: colors.redDim,
              borderRadius: BorderRadius.circular(4),
            ),
            // Permanently visible, in the same red used for destructive
            // actions. Two windows side by side, one on the app and one on
            // the console, is the normal way to use this - and the console
            // is the one where a misplaced click deletes somebody's books.
            child: Text(
              'ADMIN',
              style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w700, color: colors.red),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: colors.border),
      ),
    );

    if (!wide) {
      return Scaffold(
        appBar: appBar,
        drawer: const Drawer(child: SafeArea(child: AdminNavList(closeOnTap: true))),
        body: body,
      );
    }

    return Scaffold(
      appBar: appBar,
      body: Row(
        children: [
          Material(
            color: Theme.of(context).drawerTheme.backgroundColor ?? colors.bg2,
            child: const SizedBox(
              width: 240,
              child: SafeArea(right: false, child: AdminNavList(closeOnTap: false)),
            ),
          ),
          Container(width: 1, color: colors.border),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class AdminNavList extends ConsumerWidget {
  const AdminNavList({super.key, required this.closeOnTap});

  /// True inside the drawer, where the drawer must be dismissed before
  /// navigating; false in the always-visible sidebar, where popping would
  /// pop the page route itself.
  final bool closeOnTap;

  void _go(BuildContext context, String path) {
    if (closeOnTap) Navigator.of(context).pop();
    context.go(path);
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    if (closeOnTap) Navigator.of(context).pop();
    final confirmed = await confirmAction(
      context,
      title: 'Sign out?',
      message: "You'll need an admin account to sign back in.",
      confirmLabel: 'Sign out',
    );
    if (!confirmed) return;
    await ref.read(authRepositoryProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final location = GoRouterState.of(context).matchedLocation;
    final auth = ref.watch(authRepositoryProvider).value;
    final username = auth is AuthStateSignedIn ? auth.username : null;
    final lockouts = ref.watch(lockoutsRepositoryProvider).value?.length ?? 0;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 8),
            children: [
              for (final destination in _destinations) ...[
                if (destination.section != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(
                      destination.section!,
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w600,
                        color: colors.t3,
                      ),
                    ),
                  ),
                ListTile(
                  key: Key('nav-${destination.label.toLowerCase()}'),
                  leading: Icon(destination.icon),
                  title: Text(destination.label),
                  selected: location == destination.path,
                  trailing: destination.path == '/lockouts' && lockouts > 0
                      ? Badge(key: const Key('nav-lockouts-badge'), label: Text('$lockouts'))
                      : null,
                  onTap: () => _go(context, destination.path),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1),
        if (username != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 14, color: colors.t3),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    username,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                key: const Key('nav-connection'),
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Server address',
                onPressed: () {
                  if (closeOnTap) Navigator.of(context).pop();
                  showConnectionDialog(context);
                },
              ),
              IconButton(
                key: const Key('nav-signout'),
                icon: const Icon(Icons.logout_outlined),
                tooltip: 'Sign out',
                onPressed: () => _signOut(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
