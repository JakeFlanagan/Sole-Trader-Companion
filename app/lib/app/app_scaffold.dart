import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'app_drawer.dart';
import 'theme.dart';
import 'widgets/responsive.dart';

/// The app's mark and name, shown in the [AppScaffold] app bar in place of
/// a per-page title - the sidebar/drawer's selected destination already
/// says which page is current, so the bar itself reads as branding rather
/// than a repeated page heading.
class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    final accent = appColorsOf(context).accent;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The same SVG that produces the favicon and the installed-app
        // icons, so the thing in the tab strip and the thing in the app bar
        // cannot drift apart. Painted in the accent rather than left as
        // currentColor because an AppBar's foreground is the plain text
        // colour, and the mark is meant to carry the accent.
        SvgPicture.asset(
          'assets/brand/stc-mark.svg',
          height: 26,
          colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
          // Read out as one thing with the wordmark beside it, rather than
          // announcing "STC" twice to a screen reader.
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 9),
        Text(
          'STC App',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 1.2,
            color: accent,
          ),
        ),
      ],
    );
  }
}

/// Wraps `Scaffold` for every top-level (drawer-reachable) screen, choosing
/// between the old hamburger [AppDrawer] and a persistent [AppSidebar] based
/// on window width - narrow/phone-sized windows keep the drawer, anything at
/// or above [Breakpoints.sidebar] gets an always-visible sidebar instead, so
/// the app reads as a desktop/web app rather than a phone app once there's
/// room for one.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.title,
    required this.body,
    this.actions,
    this.leading,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  /// Overrides the default [_BrandTitle] app bar content - only meant for a
  /// screen's own in-place modes (e.g. the Inventory search field/selection
  /// count), not for restating the page name.
  final Widget? title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.sidebar;
    final border = appColorsOf(context).border;
    final appBar = AppBar(
      title: title ?? const _BrandTitle(),
      actions: actions,
      leading: leading,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: border),
      ),
    );

    if (!isWide) {
      return Scaffold(
        appBar: appBar,
        drawer: const AppDrawer(),
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
        body: body,
      );
    }

    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSidebar(),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}
