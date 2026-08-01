import 'package:flutter/material.dart';

/// Width thresholds used to switch between the mobile-style hamburger
/// drawer and a persistent desktop sidebar (see [AppScaffold] in
/// `app_scaffold.dart`). Picked above the default `flutter_test` surface
/// size (800x600) so unmodified widget tests keep exercising the drawer
/// path they were written against.
class Breakpoints {
  Breakpoints._();

  static const sidebar = 900.0;

  /// Below this width, a data table/comparison grid doesn't have room to
  /// breathe as columns - see the compact card layouts in the Items,
  /// Calculator, Tax, and Platforms screens, and [MonthlyBarChart].
  static const stackedTable = 640.0;
}

/// How wide a screen's main content is allowed to get before
/// [BoundedContent] centers it with space either side, rather than letting
/// it stretch edge-to-edge on a 1440p/4K monitor.
enum ContentWidth {
  /// Single-column forms and simple lists (Settings, item editor, Fee
  /// calculator, Expenses).
  narrow,

  /// Dashboards, stat-card grids, and multi-column data tables that want
  /// more room to breathe (Dashboard, Tax, Platforms, Inventory).
  wide,
}

/// Centers [child] and caps its width past that point, instead of letting
/// `ListView`/`Column` content (form fields, stat cards, table rows)
/// stretch the full width of a wide desktop window.
class BoundedContent extends StatelessWidget {
  const BoundedContent({
    super.key,
    required this.child,
    this.width = ContentWidth.wide,
  });

  final Widget child;
  final ContentWidth width;

  static const _maxWidths = {
    ContentWidth.narrow: 720.0,
    ContentWidth.wide: 1180.0,
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _maxWidths[width]!),
        child: child,
      ),
    );
  }
}
