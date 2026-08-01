import 'package:flutter/material.dart';

import 'divided_list.dart';
import 'panel_card.dart';

/// A single labelled stat - label, big value, optional subtitle, and an
/// [accent] color the value takes on. Purely descriptive: rendering lives
/// in [StatList].
class StatCard {
  const StatCard({
    required this.label,
    required this.value,
    this.subtitle,
    this.accent,
  });

  final String label;
  final String value;
  final String? subtitle;
  final Color? accent;
}

/// Renders [cards] as a single flush-divided list (see [dividedList],
/// [PanelCard]) - previously a grid of separately gradient-filled tiles,
/// which stood out as its own style next to every other section (Items,
/// Dashboard's To-Do/Upcoming lists, Expenses, Calculator, Tax, Platforms)
/// all sharing the same list-in-a-card look. Each stat becomes a row -
/// label/subtitle on the left, [StatCard.accent]-colored value trailing -
/// exactly like Dashboard's "Up and Coming"/"Active Items" rows.
class StatList extends StatelessWidget {
  const StatList({super.key, required this.cards});

  final List<StatCard> cards;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final valueStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );

    return PanelCard(
      flushList: true,
      child: Column(
        children: dividedList([
          for (final c in cards)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              title: Text(
                c.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: c.subtitle != null ? Text(c.subtitle!) : null,
              trailing: Text(
                c.value,
                style: valueStyle?.copyWith(color: c.accent ?? scheme.primary),
              ),
            ),
        ]),
      ),
    );
  }
}
