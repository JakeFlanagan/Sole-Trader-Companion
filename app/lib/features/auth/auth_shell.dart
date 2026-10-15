import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme.dart';
import '../../data/remote/api_config.dart';
import '../connection/connection_dialog.dart';

/// Shared frame for the signed-out screens (log in, register, password
/// reset): the brand mark as a faded watermark with the wordmark over it,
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

  /// When set, a `Connected to <host>` line is shown under the card with
  /// the server-connection gear right next to it, so the gear sits beside
  /// the thing it changes. Screens that don't talk to a server choice
  /// (password reset) leave it null.
  final Key? gearKey;
  final Key? footerKey;

  static const maxWidth = 400.0;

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
                  const _Watermark(),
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
                    const SizedBox(height: 12),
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

class _Watermark extends StatelessWidget {
  const _Watermark();

  @override
  Widget build(BuildContext context) {
    final accent = appColorsOf(context).accent;
    return Semantics(
      label: 'STC',
      child: SizedBox(
        height: 180,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Opacity on the whole mark rather than a translucent colour,
            // so the overlapping strokes blend as one flat tint instead of
            // showing darker patches where they cross.
            Opacity(
              opacity: 0.14,
              child: SvgPicture.asset(
                'assets/brand/stc-mark.svg',
                height: 180,
                colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
                excludeFromSemantics: true,
              ),
            ),
            ExcludeSemantics(
              child: Text(
                'STC',
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 6,
                  color: accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectionLine extends ConsumerWidget {
  const _ConnectionLine({required this.gearKey, this.footerKey});

  final Key gearKey;
  final Key? footerKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baseUrl = ref.watch(baseUrlProvider);
    final host = Uri.tryParse(baseUrl)?.host ?? baseUrl;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            key: footerKey,
            'Connected to $host',
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        IconButton(
          key: gearKey,
          icon: const Icon(Icons.settings_outlined, size: 18),
          tooltip: 'Server connection',
          visualDensity: VisualDensity.compact,
          onPressed: () => showConnectionDialog(context, ref),
        ),
      ],
    );
  }
}
