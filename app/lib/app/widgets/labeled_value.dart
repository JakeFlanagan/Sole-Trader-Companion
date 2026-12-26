import 'package:flutter/material.dart';

/// A small caption label above a value - used wherever a data-table column
/// collapses into a labelled field on narrow screens (Calculator, Tax).
class LabeledValue extends StatelessWidget {
  const LabeledValue({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(letterSpacing: 0.4),
        ),
        const SizedBox(height: 2),
        child,
      ],
    );
  }
}
