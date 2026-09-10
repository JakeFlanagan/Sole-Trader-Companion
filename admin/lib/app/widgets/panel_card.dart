import 'package:flutter/material.dart';

/// The app's standard "titled card" shape - a themed [Card] with a padded
/// header and either padded prose/chart content or a flush [child] of
/// divided rows (see `divided_list.dart`). Used by Dashboard, Expenses,
/// Templates, Databases, and Tax so every screen's list-in-a-card looks
/// identical instead of each hand-rolling its own padding - a divider that
/// stops short of the card's edge (because it's still wrapped in the
/// header's padding) reads as a different, tackier style than one that
/// runs flush to the border, so [flushList] is what tells this widget
/// which one it's holding.
class PanelCard extends StatelessWidget {
  const PanelCard({
    super.key,
    this.title,
    required this.child,
    this.trailing,
    this.flushList = false,
    this.color,
  });

  /// Omit for a card with no header - e.g. a stat list that already sits
  /// under a screen with its own heading and doesn't need a second one.
  final String? title;
  final Widget child;
  final Widget? trailing;

  /// True when [child] is a [Column] of rows with a hairline [Divider]
  /// between each (see `dividedList`) - each row should pad itself (e.g.
  /// via `ListTile.contentPadding`) so those dividers reach the card's full
  /// width. False for ordinary padded content (a chart, a paragraph).
  final bool flushList;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            const SizedBox(height: 10),
          ] else
            const SizedBox(height: 4),
          if (flushList)
            Padding(padding: const EdgeInsets.only(bottom: 4), child: child)
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: child,
            ),
        ],
      ),
    );
  }
}
