import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme.dart';
import '../../data/remote/api_config.dart';
import '../connection/connection_dialog.dart';

/// Shared frame for the signed-out screens (log in, register, password
/// reset): the STC mark and name with what it stands for underneath,
/// then the form in a card of fixed maximum width, centred on the screen
/// rather than stretched edge to edge.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    this.title,
    required this.children,
    this.gearKey,
    this.footerKey,
  });

  /// Left out where the submit button already says it ("Log in").
  final String? title;
  final List<Widget> children;

  /// When set, a pill under the card shows the server's address with a
  /// gear, and opens the server-connection dialog. Screens that don't talk to a server choice
  /// (password reset) leave it null.
  final Key? gearKey;
  final Key? footerKey;

  static const maxWidth = 340.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Brand(),
                  const SizedBox(height: 24),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (title != null) ...[
                            Text(
                              title!,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 20),
                          ],
                          ...children,
                        ],
                      ),
                    ),
                  ),
                  if (gearKey != null) ...[
                    const SizedBox(height: 16),
                    _ConnectionLine(gearKey: gearKey!, footerKey: footerKey),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  // Same shape as the admin console's sign-in header (wordmark, then a
  // line saying what this is), with the scale mark in front instead of
  // the ADMIN tag, so the two read as siblings.
  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/brand/stc-mark.svg',
              height: 34,
              colorFilter: ColorFilter.mode(colors.accent, BlendMode.srcIn),
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 10),
            Text(
              'STC',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 30,
                letterSpacing: 2,
                color: colors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          "Sole Trader's Companion",
          style: TextStyle(fontSize: 14, color: colors.t2),
        ),
      ],
    );
  }
}

class _ConnectionLine extends ConsumerWidget {
  const _ConnectionLine({required this.gearKey, this.footerKey});

  final Key gearKey;
  final Key? footerKey;

  // Same pill as the admin console's sign-in, with a gear so it matches
  // the "tap the gear" wording in the self-host guide.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final baseUrl = ref.watch(baseUrlProvider);
    final host = Uri.tryParse(baseUrl)?.host ?? baseUrl;
    return Tooltip(
      message: 'Server connection',
      child: TextButton.icon(
        key: gearKey,
        onPressed: () => showConnectionDialog(context, ref),
        style: TextButton.styleFrom(
          backgroundColor: colors.accent.withValues(alpha: 0.1),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        icon: Icon(Icons.settings_outlined, size: 16, color: colors.accent),
        label: Text(
          key: footerKey,
          host,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, color: colors.t3),
        ),
      ),
    );
  }
}
