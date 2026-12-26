import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/admin_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/theme.dart';
import '../../app/widgets/async_section.dart';
import '../../app/widgets/dialogs.dart';
import '../../data/remote/admin_models.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/auth_repository.dart';

/// Account management: who exists, who is signed in, and the four things
/// an operator can do about it.
///
/// Actions on your own account are shown greyed out rather than hidden.
/// The backend refuses them (you cannot disable, delete or admin-reset
/// yourself), and a menu that silently has fewer items on one row than
/// every other row reads as a rendering bug; a disabled item with a reason
/// reads as a rule.
class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<AdminUser> _filtered(List<AdminUser> users) {
    if (_query.isEmpty) return users;
    final needle = _query.toLowerCase();
    return users
        .where((u) =>
            u.username.toLowerCase().contains(needle) ||
            (u.email?.toLowerCase().contains(needle) ?? false))
        .toList();
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    try {
      await action();
      if (!mounted) return;
      showResult(context, success);
    } catch (error) {
      if (!mounted) return;
      showResult(context, describeError(error), failed: true);
    }
  }

  Future<void> _toggleDisabled(AdminUser user) async {
    final disabling = !user.disabled;
    final confirmed = await confirmAction(
      context,
      title: disabling ? 'Disable ${user.username}?' : 'Enable ${user.username}?',
      message: disabling
          ? 'They will not be able to sign in, and the access token they '
              'already hold stops working immediately. Their data is untouched, '
              'and you can enable them again at any time.'
          : 'They will be able to sign in again straight away.',
      confirmLabel: disabling ? 'Disable' : 'Enable',
      destructive: disabling,
    );
    if (!confirmed) return;
    await _run(
      () => ref.read(usersRepositoryProvider.notifier).setDisabled(
            userId: user.id,
            disabled: disabling,
          ),
      disabling ? '${user.username} disabled.' : '${user.username} enabled.',
    );
  }

  Future<void> _revokeSessions(AdminUser user) async {
    final confirmed = await confirmAction(
      context,
      title: 'End every session for ${user.username}?',
      message: 'Signs out ${plural(user.sessions, 'client')}. Their password '
          'does not change, so they can sign straight back in.',
      confirmLabel: 'End sessions',
    );
    if (!confirmed) return;
    try {
      final revoked = await ref.read(usersRepositoryProvider.notifier).revokeSessions(user.id);
      if (!mounted) return;
      showResult(context, 'Ended ${plural(revoked, 'session')} for ${user.username}.');
    } catch (error) {
      if (!mounted) return;
      showResult(context, describeError(error), failed: true);
    }
  }

  Future<void> _resetPassword(AdminUser user) async {
    final password = await promptForNewPassword(context, username: user.username);
    if (password == null || !mounted) return;
    await _run(
      () => ref.read(usersRepositoryProvider.notifier).resetPassword(
            userId: user.id,
            newPassword: password,
          ),
      'Password reset for ${user.username}. Every session ended.',
    );
  }

  Future<void> _delete(AdminUser user) async {
    final confirmed = await confirmByTyping(
      context,
      title: 'Delete ${user.username}?',
      message: 'The account and its sessions are gone permanently. Their '
          'database files are NOT deleted - they are left on disk as an '
          'orphaned directory, and you can clear them separately from the '
          'Storage screen.',
      phrase: user.username,
      confirmLabel: 'Delete account',
    );
    if (!confirmed || !mounted) return;

    try {
      final deleted = await ref.read(usersRepositoryProvider.notifier).delete(user.id);
      if (!mounted) return;
      showResult(context, '${deleted.username} deleted.');
      if (deleted.orphanedBytes > 0) await _offerOrphanCleanup(user.id, deleted);
    } catch (error) {
      if (!mounted) return;
      showResult(context, describeError(error), failed: true);
    }
  }

  /// Offered straight after the delete, while the operator still has the
  /// account in mind. Declining is the safe answer and leaves the files
  /// exactly where the backend put them.
  Future<void> _offerOrphanCleanup(int userId, DeletedAccount deleted) async {
    final confirmed = await confirmByTyping(
      context,
      title: 'Delete their files too?',
      message: '${deleted.username} left ${plural(deleted.orphanedDatabases, 'database')} '
          'and their backups behind, ${formatBytes(deleted.orphanedBytes)} in total. '
          'Deleting them cannot be undone, and the backups go with them.\n\n'
          'Leaving them costs nothing but disk, and they stay listed on the '
          'Storage screen.',
      phrase: 'delete',
      confirmLabel: 'Delete files',
    );
    if (!confirmed || !mounted) return;
    try {
      final freed = await ref.read(storageRepositoryProvider.notifier).deleteOrphan(userId);
      if (!mounted) return;
      showResult(context, 'Freed ${formatBytes(freed)}.');
    } catch (error) {
      if (!mounted) return;
      showResult(context, describeError(error), failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(usersRepositoryProvider);
    final auth = ref.watch(authRepositoryProvider).value;
    final selfId = auth is AuthStateSignedIn ? auth.userId : null;

    return AdminScaffold(
      title: 'Users',
      actions: [
        IconButton(
          key: const Key('users-refresh'),
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh',
          onPressed: () => ref.read(usersRepositoryProvider.notifier).refresh(),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: TextField(
              key: const Key('users-search'),
              controller: _search,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: const InputDecoration(
                labelText: 'Search',
                prefixIcon: Icon(Icons.search, size: 18),
                hintText: 'username or email',
              ),
            ),
          ),
          Expanded(
            child: AsyncSection<List<AdminUser>>(
              value: users,
              onRetry: () => ref.read(usersRepositoryProvider.notifier).refresh(),
              builder: (context, all) {
                final rows = _filtered(all);
                if (rows.isEmpty) {
                  return Center(
                    child: Text(
                      all.isEmpty ? 'No accounts.' : 'No account matches "$_query".',
                      style: TextStyle(color: appColorsOf(context).t2),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final user = rows[index];
                    return _UserRow(
                      user: user,
                      isSelf: user.id == selfId,
                      onToggleDisabled: () => _toggleDisabled(user),
                      onRevokeSessions: () => _revokeSessions(user),
                      onResetPassword: () => _resetPassword(user),
                      onDelete: () => _delete(user),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

enum _UserAction { toggleDisabled, revokeSessions, resetPassword, delete }

class _UserRow extends StatelessWidget {
  const _UserRow({
    required this.user,
    required this.isSelf,
    required this.onToggleDisabled,
    required this.onRevokeSessions,
    required this.onResetPassword,
    required this.onDelete,
  });

  final AdminUser user;
  final bool isSelf;
  final VoidCallback onToggleDisabled;
  final VoidCallback onRevokeSessions;
  final VoidCallback onResetPassword;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);

    return ListTile(
      key: Key('user-row-${user.id}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: user.disabled ? colors.bg3 : colors.accent.withValues(alpha: 0.15),
        child: Icon(
          user.isAdmin ? Icons.shield_outlined : Icons.person_outline,
          size: 18,
          color: user.disabled ? colors.t3 : colors.accent,
        ),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              user.username,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: user.disabled ? colors.t3 : colors.t1,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (user.isAdmin) _Pill(label: 'admin', color: colors.purple),
          if (user.disabled) _Pill(label: 'disabled', color: colors.red),
          if (isSelf) _Pill(label: 'you', color: colors.cyan),
        ],
      ),
      subtitle: Text(
        [
          user.email ?? 'no email',
          'joined ${formatTimestamp(user.createdAt)}',
          user.sessions > 0 ? plural(user.sessions, 'session') : 'signed out',
        ].join('  ·  '),
        style: TextStyle(fontSize: 12, color: colors.t3),
      ),
      trailing: PopupMenuButton<_UserAction>(
        key: Key('user-menu-${user.id}'),
        tooltip: 'Actions',
        onSelected: (action) {
          switch (action) {
            case _UserAction.toggleDisabled:
              onToggleDisabled();
            case _UserAction.revokeSessions:
              onRevokeSessions();
            case _UserAction.resetPassword:
              onResetPassword();
            case _UserAction.delete:
              onDelete();
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: _UserAction.toggleDisabled,
            enabled: !isSelf,
            child: Text(
              user.disabled
                  ? 'Enable account'
                  : isSelf
                      ? 'Disable account (not your own)'
                      : 'Disable account',
            ),
          ),
          PopupMenuItem(
            value: _UserAction.revokeSessions,
            enabled: user.sessions > 0,
            child: Text(user.sessions > 0 ? 'End all sessions' : 'No sessions to end'),
          ),
          PopupMenuItem(
            value: _UserAction.resetPassword,
            enabled: !isSelf,
            child: Text(isSelf ? 'Reset password (use the app)' : 'Reset password'),
          ),
          PopupMenuItem(
            value: _UserAction.delete,
            enabled: !isSelf,
            child: Text(
              isSelf ? 'Delete account (not your own)' : 'Delete account',
              style: TextStyle(color: isSelf ? null : colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color),
      ),
    );
  }
}
