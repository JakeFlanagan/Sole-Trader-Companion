import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stc_admin_flutter/data/remote/admin_models.dart';
import 'package:stc_admin_flutter/data/remote/api_exception.dart';

import '../support/fakes.dart';

void main() {
  testWidgets('an unsigned-in visitor gets the login screen, not the console', (tester) async {
    await pumpConsole(
      tester,
      adminApi: FakeAdminApi(),
      tokenStorage: FakeTokenStorage(),
    );

    expect(find.byKey(const Key('login-submit')), findsOneWidget);
    expect(find.byKey(const Key('nav-users')), findsNothing);
  });

  testWidgets('the overview opens on the figures and the things needing attention', (tester) async {
    final api = FakeAdminApi(
      system: sampleSystem(users: 5, disabledUsers: 1, admins: 1, lockouts: 2, smtp: false),
      storage: sampleStorage(orphans: [
        {'user_id': 9, 'database_count': 1, 'total_bytes': 2048, 'modified': '2026-01-01 00:00:00'},
      ]),
    );
    await pumpConsole(tester, adminApi: api);

    // Twice: the sidebar destination and the app bar heading.
    expect(find.text('Overview'), findsNWidgets(2));
    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.textContaining('2 accounts locked out'), findsOneWidget);
    expect(find.textContaining('1 account disabled'), findsOneWidget);
    expect(find.textContaining('orphaned director'), findsOneWidget);
    // An unconfigured SMTP host is not an error anywhere in the backend,
    // and is why password reset appears to do nothing. Surfacing it is
    // most of the point of this panel.
    expect(find.textContaining('No SMTP configured'), findsOneWidget);
    // One admin account is a single point of failure worth naming.
    expect(find.textContaining('Only one administrator'), findsOneWidget);
  });

  testWidgets('the sidebar badges how many people are locked out', (tester) async {
    final api = FakeAdminApi(lockouts: [
      const Lockout(username: 'sam', lockedUntil: '2099-01-01 00:00:00'),
    ]);
    await pumpConsole(tester, adminApi: api);

    expect(find.byKey(const Key('nav-lockouts-badge')), findsOneWidget);
  });

  testWidgets('users list shows each account, its role and its sessions', (tester) async {
    final api = FakeAdminApi(users: [
      sampleUser(id: 7, username: 'admin', role: 'admin'),
      sampleUser(id: 8, username: 'sam', role: 'user', sessions: 0, email: 'sam@example.com'),
      sampleUser(id: 9, username: 'disabled_sam', role: 'user', disabled: true),
    ]);
    await pumpConsole(tester, adminApi: api);
    await navigateTo(tester, 'Users');

    expect(find.byKey(const Key('user-row-7')), findsOneWidget);
    expect(find.byKey(const Key('user-row-8')), findsOneWidget);
    expect(find.text('admin'), findsWidgets);
    expect(find.text('disabled'), findsOneWidget);
    expect(find.text('you'), findsOneWidget, reason: 'the signed-in account is marked');
    expect(find.textContaining('signed out'), findsOneWidget);
  });

  testWidgets('search narrows the list to one account', (tester) async {
    final api = FakeAdminApi(users: [
      sampleUser(id: 7, username: 'admin'),
      sampleUser(id: 8, username: 'sam', role: 'user'),
    ]);
    await pumpConsole(tester, adminApi: api);
    await navigateTo(tester, 'Users');

    await tester.enterText(find.byKey(const Key('users-search')), 'sam');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('user-row-8')), findsOneWidget);
    expect(find.byKey(const Key('user-row-7')), findsNothing);
  });

  testWidgets('the actions the backend refuses on your own account are disabled, not hidden', (tester) async {
    final api = FakeAdminApi(users: [sampleUser(id: 7, username: 'admin')]);
    await pumpConsole(tester, adminApi: api);
    await navigateTo(tester, 'Users');

    await tester.tap(find.byKey(const Key('user-menu-7')));
    await tester.pumpAndSettle();

    final delete = tester.widget<PopupMenuItem<dynamic>>(
      find.byWidgetPredicate(
        (widget) => widget is PopupMenuItem && widget.enabled == false,
        description: 'a disabled menu item',
      ).first,
    );
    expect(delete.enabled, isFalse);
    expect(find.text('Delete account (not your own)'), findsOneWidget);
    expect(find.text('Reset password (use the app)'), findsOneWidget);
  });

  testWidgets('deleting an account needs its name typed before the button works', (tester) async {
    final api = FakeAdminApi(users: [
      sampleUser(id: 7, username: 'admin'),
      sampleUser(id: 8, username: 'sam', role: 'user'),
    ]);
    await pumpConsole(tester, adminApi: api);
    await navigateTo(tester, 'Users');

    await tester.tap(find.byKey(const Key('user-menu-8')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();

    // Confirm is dead until the exact username is typed. This is the only
    // thing standing between a mis-click and somebody's account.
    final before = tester.widget<TextButton>(find.byKey(const Key('confirm-typed')));
    expect(before.onPressed, isNull);
    expect(api.calls, isNot(contains('deleteUser:8')));

    await tester.enterText(find.byKey(const Key('confirm-phrase-field')), 'sam');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-typed')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('deleteUser:8'));
  });

  testWidgets('a rejected password is never sent, and an accepted one is', (tester) async {
    final api = FakeAdminApi(users: [
      sampleUser(id: 7, username: 'admin'),
      sampleUser(id: 8, username: 'sam', role: 'user'),
    ]);
    await pumpConsole(tester, adminApi: api);
    await navigateTo(tester, 'Users');

    await tester.tap(find.byKey(const Key('user-menu-8')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset password'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('new-password-field')), 'short');
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextButton>(find.byKey(const Key('reset-password-confirm'))).onPressed,
      isNull,
      reason: 'the backend requires eight characters, so the round trip is pointless',
    );

    await tester.enterText(find.byKey(const Key('new-password-field')), 'long-enough-1');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reset-password-confirm')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('resetPassword:8:long-enough-1'));
  });

  testWidgets('clearing a lockout asks first, then calls the backend', (tester) async {
    final api = FakeAdminApi(lockouts: [
      const Lockout(username: 'sam', lockedUntil: '2099-01-01 00:00:00'),
    ]);
    await pumpConsole(tester, adminApi: api);
    await navigateTo(tester, 'Lockouts');

    expect(find.byKey(const Key('lockout-sam')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lockout-clear-sam')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-action')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('clearLockout:sam'));
    expect(find.text('Nobody is locked out.'), findsOneWidget);
  });

  testWidgets('storage lists databases and offers a backup of somebody else\'s', (tester) async {
    final api = FakeAdminApi();
    await pumpConsole(tester, adminApi: api);
    await navigateTo(tester, 'Storage');

    await tester.tap(find.byKey(const Key('storage-account-7')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('storage-backup-7-books')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-action')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('backupDatabase:7:books'));
  });

  testWidgets('deleting an orphaned directory needs its user id typed', (tester) async {
    final api = FakeAdminApi(
      storage: sampleStorage(orphans: [
        {'user_id': 9, 'database_count': 2, 'total_bytes': 4096, 'modified': '2026-01-01 00:00:00'},
      ]),
    );
    await pumpConsole(tester, adminApi: api);
    await navigateTo(tester, 'Storage');

    expect(find.byKey(const Key('orphan-9')), findsOneWidget);
    await tester.tap(find.byKey(const Key('orphan-delete-9')));
    await tester.pumpAndSettle();

    expect(tester.widget<TextButton>(find.byKey(const Key('confirm-typed'))).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('confirm-phrase-field')), '9');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-typed')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('deleteOrphan:9'));
  });

  testWidgets('the backend screen reports what is running and what is missing', (tester) async {
    final api = FakeAdminApi(system: sampleSystem(redis: false));
    await pumpConsole(tester, adminApi: api);
    await navigateTo(tester, 'Backend');

    expect(find.text('abc1234'), findsOneWidget);
    expect(find.textContaining('Redis not configured'), findsOneWidget);

    // The origins list is what a CORS failure sends you to check, so it
    // has to actually be on this screen rather than only in settings.cfg.
    await tester.scrollUntilVisible(
      find.text('Allowed origins'),
      300,
      // .first because the rows use SelectableText, which brings a
      // Scrollable of its own along for the ride.
      scrollable: find
          .descendant(
            of: find.byKey(const Key('system-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Allowed origins'), findsOneWidget);
  });

  testWidgets('a failed request explains itself and offers a retry', (tester) async {
    final api = FakeAdminApi()..failEverythingWith = const ApiException('Backend unreachable');
    await pumpConsole(tester, adminApi: api);

    expect(find.byKey(const Key('async-retry')), findsOneWidget);
    expect(find.text('Backend unreachable'), findsOneWidget);
  });
}
