import 'package:flutter/material.dart';

/// Interleaves a hairline [Divider] between each of [children] - the flush,
/// "built into the card's border" row separator used throughout the app
/// (Items, Dashboard, Expenses, Templates, Databases, Tax) instead of every
/// screen hand-rolling its own index-based divider loop, which is how the
/// same idea drifted into several slightly different-looking treatments.
///
/// Callers are responsible for the surrounding frame: put this directly in
/// a [Column] with no horizontal padding of its own (each row should pad
/// itself, e.g. via `ListTile.contentPadding`) so the dividers reach the
/// full width of the enclosing [Card] rather than floating short of it.
List<Widget> dividedList(List<Widget> children) {
  if (children.isEmpty) return const [];
  return [
    for (var i = 0; i < children.length; i++) ...[
      if (i > 0) const Divider(height: 1),
      children[i],
    ],
  ];
}
