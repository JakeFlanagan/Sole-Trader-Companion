import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/widgets/responsive.dart';
import '../../app/widgets/stat_card.dart';
import '../../data/remote/api_exception.dart';
import '../../data/repositories/platforms_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/platform_stat.dart';

/// A single labelled row in the platform comparison table
/// ([_PlatformComparisonTable]), e.g. "Revenue" or "Fee %".
class _MetricRow {
  const _MetricRow(this.label, this.valueOf);

  final String label;
  final String Function(PlatformStat) valueOf;
}

class PlatformsScreen extends ConsumerWidget {
  const PlatformsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(platformsRepositoryProvider);
    final currencySymbol =
        ref.watch(settingsRepositoryProvider).value?.currencySymbol ?? '£';

    return AppScaffold(
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () =>
              ref.read(platformsRepositoryProvider.notifier).refresh(),
        ),
      ],
      body: snapshotAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            error is ApiException ? error.message : 'Something went wrong.',
          ),
        ),
        data: (snapshot) {
          final rows = snapshot.platforms
              .where((p) => p.soldCount > 0 || p.paidCount > 0)
              .toList();
          final isStale =
              DateTime.now().difference(snapshot.fetchedAt) >
              const Duration(minutes: 2);

          if (rows.isEmpty) {
            return const Center(child: Text('No platform activity yet.'));
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(platformsRepositoryProvider.notifier).refresh(),
            child: BoundedContent(
              width: ContentWidth.wide,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (isStale)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Offline - showing the last-fetched snapshot',
                      ),
                    ),
                  StatList(
                    cards: [
                      for (final p in rows)
                        StatCard(
                          label: p.platform,
                          value: formatCurrency(currencySymbol, p.revenue),
                          subtitle:
                              '${formatCurrency(currencySymbol, p.profit)} profit · ${p.soldCount} sold',
                          accent: p.profit >= 0 ? Colors.green : Colors.red,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _PlatformComparisonTable(
                    platforms: rows,
                    currencySymbol: currencySymbol,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Platform comparison table, transposed relative to a typical data table:
/// each platform is a column so figures for the same metric line up in a
/// single row, making it easy to scan across platforms. The metric-label
/// column stays pinned on the left while the platform columns scroll
/// horizontally as a group, so the pinned labels remain a usable reference
/// even when there are more platforms than fit on screen.
class _PlatformComparisonTable extends StatelessWidget {
  const _PlatformComparisonTable({
    required this.platforms,
    required this.currencySymbol,
  });

  final List<PlatformStat> platforms;
  final String currencySymbol;

  static const _headerHeight = 48.0;
  static const _rowHeight = 40.0;
  static const _labelColumnWidth = 130.0;
  static const _platformColumnWidth = 104.0;

  List<_MetricRow> _metricRows() => [
        _MetricRow(
          'Revenue',
          (p) => formatCurrency(currencySymbol, p.revenue),
        ),
        _MetricRow(
          'Profit',
          (p) => formatCurrency(currencySymbol, p.profit),
        ),
        _MetricRow('Sold', (p) => '${p.soldCount}'),
        _MetricRow(
          'Avg days to sell',
          (p) => p.avgDaysToSell != null ? '${p.avgDaysToSell}d' : '-',
        ),
        _MetricRow(
          'Avg discount',
          (p) =>
              p.avgDiscountPercent != null ? '${p.avgDiscountPercent}%' : '-',
        ),
        _MetricRow(
          'Sell-through',
          (p) => p.sellThroughRate != null ? '${p.sellThroughRate}%' : '-',
        ),
        _MetricRow(
          'Fee %',
          (p) => p.feePercent != null ? '${p.feePercent}%' : '-',
        ),
        _MetricRow('Returns', (p) => '${p.returnCount}'),
        _MetricRow('Refunds', (p) => '${p.refundCount}'),
        _MetricRow(
          'Value lost',
          (p) => p.valueLost > 0
              ? formatCurrency(currencySymbol, p.valueLost)
              : '-',
        ),
      ];

  static const _cardPadding = 8.0;

  @override
  Widget build(BuildContext context) {
    final metricRows = _metricRows();

    // Below Breakpoints.stackedTable, even the pinned-label-column scroll
    // trick isn't enough - a phone doesn't have room for more than one
    // platform's worth of columns. Un-transpose instead: one card per
    // platform with its metrics listed vertically, so the page scrolls the
    // way mobile users expect (down, not sideways) regardless of how many
    // platforms are configured.
    if (MediaQuery.sizeOf(context).width < Breakpoints.stackedTable) {
      final labelStyle = Theme.of(context).textTheme.bodyMedium;
      final valueStyle = Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
      return Column(
        children: [
          for (var i = 0; i < platforms.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      platforms[i].platform,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final row in metricRows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(row.label, style: labelStyle),
                            ),
                            Text(row.valueOf(platforms[i]), style: valueStyle),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    }

    final dividerColor = Theme.of(context).dividerColor;
    final headerStyle = Theme.of(context).textTheme.titleSmall;
    final labelStyle = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);

    BoxDecoration cellDecoration({double width = 1}) => BoxDecoration(
          border: Border(
            bottom: BorderSide(color: dividerColor, width: width),
          ),
        );

    final tableHeight = _headerHeight + _rowHeight * metricRows.length;

    // A vertical bar matching the weight/color of the thicker rule under
    // the platform headers, used to separate the label column from the
    // platform columns and each platform column from the next.
    Widget verticalDivider() => Container(
          width: 2,
          height: tableHeight,
          color: dividerColor,
        );

    final labelColumn = SizedBox(
      width: _labelColumnWidth,
      child: Column(
        children: [
          const SizedBox(height: _headerHeight),
          for (final row in metricRows)
            Container(
              height: _rowHeight,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              decoration: cellDecoration(),
              child: Text(row.label, style: labelStyle),
            ),
        ],
      ),
    );

    final platformChildren = <Widget>[];
    for (var i = 0; i < platforms.length; i++) {
      if (i > 0) platformChildren.add(verticalDivider());
      final p = platforms[i];
      platformChildren.add(
        SizedBox(
          width: _platformColumnWidth,
          child: Column(
            children: [
              Container(
                height: _headerHeight,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: cellDecoration(width: 2),
                child: Text(
                  p.platform,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: headerStyle,
                ),
              ),
              for (final row in metricRows)
                Container(
                  height: _rowHeight,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  decoration: cellDecoration(),
                  child: Text(row.valueOf(p)),
                ),
            ],
          ),
        ),
      );
    }
    final platformColumns = Row(children: platformChildren);

    // Below its natural width, the table hugs its content and centers
    // rather than stretching the card edge-to-edge for just a couple of
    // platforms. Past that width - more platforms than fit - the card
    // fills the available space and the platform columns become a
    // horizontally scrolling region, with the metric-label column pinned
    // on the left as the fixed reference point to scroll against.
    return LayoutBuilder(
      builder: (context, constraints) {
        final naturalWidth =
            _labelColumnWidth +
            2 + // divider between the label column and platform columns
            platforms.length * _platformColumnWidth +
            (platforms.length - 1) * 2 + // dividers between platform columns
            _cardPadding * 2;
        final fits = naturalWidth <= constraints.maxWidth;

        final card = Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(_cardPadding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                labelColumn,
                verticalDivider(),
                if (fits)
                  platformColumns
                else
                  Flexible(
                    child: Scrollbar(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: platformColumns,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );

        return fits ? Center(child: card) : card;
      },
    );
  }
}
