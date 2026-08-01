import 'package:flutter/material.dart';

import '../formatting.dart';
import 'responsive.dart';

/// A simple month-by-month bar chart - port of `monthlyBarChartSVG()` in
/// `stc-old-frontend/static/js/format.js` (shared there by the Dashboard's
/// revenue/profit trend and the Tax tab's monthly earnings chart) to plain
/// Flutter widgets instead of hand-built SVG. `byMonth` keys are "YYYY-MM",
/// sorted ascending; a negative value draws as a zero-height (or, in the
/// compact layout, zero-width) bar in red, with its real value still shown
/// as the label beside it.
///
/// Below [Breakpoints.stackedTable] the usual column chart would need
/// horizontal scrolling to see more than a few months, which fights a
/// mobile user's instinct to scroll the page down - so months become rows
/// instead of columns, each with a horizontal bar, and the chart grows
/// down the page like the rest of the list.
class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({
    super.key,
    required this.byMonth,
    required this.formatValue,
  });

  final Map<String, double> byMonth;
  final String Function(double) formatValue;

  @override
  Widget build(BuildContext context) {
    final months = byMonth.keys.toList()..sort();
    if (months.isEmpty) {
      return Text(
        'No data in range.',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }

    final max = months
        .map((m) => byMonth[m]!)
        .fold<double>(0, (a, b) => a > b ? a : b);
    final scheme = Theme.of(context).colorScheme;

    if (MediaQuery.sizeOf(context).width < Breakpoints.stackedTable) {
      return Column(
        children: [
          for (final month in months)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      formatMonthLabel(month),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: max > 0
                          ? (byMonth[month]!.clamp(0, max) / max)
                          : 0,
                      child: Container(
                        height: 16,
                        decoration: BoxDecoration(
                          color: byMonth[month]! < 0
                              ? scheme.error
                              : scheme.primary,
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 64,
                    child: Text(
                      formatValue(byMonth[month]!),
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    const chartHeight = 120.0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final month in months)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatValue(byMonth[month]!),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 40,
                    height: max > 0
                        ? (byMonth[month]!.clamp(0, max) / max) * chartHeight +
                              2
                        : 2,
                    decoration: BoxDecoration(
                      color: byMonth[month]! < 0
                          ? scheme.error
                          : scheme.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatMonthLabel(month),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
