import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/widgets/divided_list.dart';
import '../../app/widgets/labeled_value.dart';
import '../../app/widgets/monthly_bar_chart.dart';
import '../../app/widgets/panel_card.dart';
import '../../app/widgets/responsive.dart';
import '../../app/widgets/stat_card.dart';
import '../../data/remote/api_exception.dart';
import '../../data/repositories/items_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/tax_repository.dart';

class TaxScreen extends ConsumerStatefulWidget {
  const TaxScreen({super.key});

  @override
  ConsumerState<TaxScreen> createState() => _TaxScreenState();
}

class _TaxScreenState extends ConsumerState<TaxScreen> {
  DateTime? _from;
  DateTime? _to;

  TaxRange get _range => TaxRange(from: _iso(_from), to: _iso(_to));

  String? _iso(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _from : _to) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => isFrom ? _from = picked : _to = picked);
    await ref.read(taxRepositoryProvider.notifier).load(_range);
  }

  Future<void> _fixUnaccounted(int localId) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    try {
      await ref
          .read(itemsRepositoryProvider)
          .setPaidDate(localId, _iso(picked)!);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save: ${e.message}')));
      return;
    }
    await ref.read(taxRepositoryProvider.notifier).load(_range);
  }

  Future<void> _exportCsv() async {
    try {
      final csv = await ref
          .read(taxRepositoryProvider.notifier)
          .exportCsv(_range);
      await Clipboard.setData(ClipboardData(text: csv));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('CSV copied to clipboard.')));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportAsync = ref.watch(taxRepositoryProvider);
    final currencySymbol =
        ref.watch(settingsRepositoryProvider).value?.currencySymbol ?? '£';
    final compact =
        MediaQuery.sizeOf(context).width < Breakpoints.stackedTable;

    return AppScaffold(
      body: reportAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            error is ApiException ? error.message : 'Something went wrong.',
          ),
        ),
        data: (report) {
          final totals = report.totals;
          num total(String key) => (totals[key] as num?) ?? 0;

          return BoundedContent(
            width: ContentWidth.wide,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // A plain "From"/"To" button pair didn't read as a date
                // filter to a new user - this label plus the calendar
                // icons on the buttons make that legible without growing
                // into its own banner/panel eating the top of the screen.
                Text(
                  'DATE RANGE',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(letterSpacing: 0.5),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('tax-from-button'),
                        onPressed: () => _pickDate(isFrom: true),
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                        label: Text(
                          _from == null ? 'From' : formatDate(_iso(_from)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('tax-to-button'),
                        onPressed: () => _pickDate(isFrom: false),
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                        label: Text(
                          _to == null ? 'To' : formatDate(_iso(_to)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (report.unaccounted.isNotEmpty)
                  Card(
                    key: const Key('tax-unaccounted-panel'),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${report.unaccounted.length} paid item(s) missing a payment date',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const Text(
                                'Marked Sold / Paid but no payment date - left out of every total until fixed.',
                              ),
                            ],
                          ),
                        ),
                        ...dividedList([
                          for (final i in report.unaccounted)
                            ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              title: Text(i['name'] as String? ?? ''),
                              trailing: TextButton(
                                onPressed: () {
                                  final matches =
                                      (ref.read(itemsListProvider).value ??
                                              const [])
                                          .where(
                                            (it) => it.serverId == i['id'],
                                          );
                                  if (matches.isNotEmpty) {
                                    _fixUnaccounted(matches.first.localId);
                                  }
                                },
                                child: const Text('Set date'),
                              ),
                            ),
                        ]),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                StatList(
                  cards: [
                    StatCard(
                      label: 'Net profit',
                      value: formatCurrency(currencySymbol, total('profit')),
                      accent: total('profit') >= 0 ? Colors.green : Colors.red,
                    ),
                    StatCard(
                      label: 'Revenue',
                      value: formatCurrency(currencySymbol, total('revenue')),
                      subtitle: '${total('count')} sales',
                    ),
                    StatCard(
                      label: 'Costs',
                      value: formatCurrency(currencySymbol, total('costs')),
                    ),
                    StatCard(
                      label: 'Fees',
                      value: formatCurrency(currencySymbol, total('fees')),
                    ),
                    StatCard(
                      label: 'Shipping',
                      value: formatCurrency(currencySymbol, total('shipping')),
                    ),
                    StatCard(
                      label: 'Expenses',
                      value: formatCurrency(
                        currencySymbol,
                        total('expenses_total'),
                      ),
                    ),
                    StatCard(
                      label: 'Return shipping',
                      value: formatCurrency(
                        currencySymbol,
                        total('return_shipping_total'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (report.items.isNotEmpty) ...[
                  PanelCard(
                    title: 'Earnings by month',
                    child: MonthlyBarChart(
                      byMonth: () {
                        final byMonth = <String, double>{};
                        for (final i in report.items) {
                          final paidDate = i['paid_date'] as String?;
                          if (paidDate == null || paidDate.length < 7) {
                            continue;
                          }
                          final month = paidDate.substring(0, 7);
                          byMonth[month] =
                              (byMonth[month] ?? 0) +
                              ((i['sale_price'] as num?)?.toDouble() ?? 0);
                        }
                        return byMonth;
                      }(),
                      formatValue: (v) => formatCurrency(currencySymbol, v),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (report.quarterlyTrend.isNotEmpty)
                  PanelCard(
                    key: const Key('tax-quarterly-table'),
                    title: 'Tax year breakdown',
                    flushList: compact,
                    child: compact
                        ? _quarterlyCompactList(
                            report.quarterlyTrend,
                            currencySymbol,
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('Tax year')),
                                DataColumn(label: Text('Quarter')),
                                DataColumn(
                                  label: Text('Revenue'),
                                  numeric: true,
                                ),
                                DataColumn(
                                  label: Text('Expenses'),
                                  numeric: true,
                                ),
                                DataColumn(
                                  label: Text('Return shipping'),
                                  numeric: true,
                                ),
                                DataColumn(
                                  label: Text('Profit'),
                                  numeric: true,
                                ),
                                DataColumn(
                                  label: Text('Sales'),
                                  numeric: true,
                                ),
                              ],
                              rows: [
                                for (final q in report.quarterlyTrend)
                                  DataRow(
                                    cells: [
                                      DataCell(
                                        Text(q['tax_year'] as String? ?? ''),
                                      ),
                                      DataCell(
                                        Text(q['quarter'] as String? ?? ''),
                                      ),
                                      DataCell(
                                        Text(
                                          formatCurrency(
                                            currencySymbol,
                                            (q['revenue'] as num?)?.toDouble(),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          formatCurrency(
                                            currencySymbol,
                                            (q['expenses_total'] as num?)
                                                ?.toDouble(),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          formatCurrency(
                                            currencySymbol,
                                            (q['return_shipping_total']
                                                    as num?)
                                                ?.toDouble(),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          formatCurrency(
                                            currencySymbol,
                                            (q['profit'] as num?)?.toDouble(),
                                          ),
                                        ),
                                      ),
                                      DataCell(Text('${q['count']}')),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'The trading allowance covers the first ${formatCurrency(currencySymbol, 1000)} of income. Record the platform balance date as the payment date. This is not tax advice.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Center(
                  child: FilledButton.icon(
                    key: const Key('tax-export-csv-button'),
                    onPressed: _exportCsv,
                    style: FilledButton.styleFrom(
                      // The theme's default FilledButton padding is snug
                      // enough (0 horizontal) that icon+label combos read
                      // as cramped against the edges - a bit more room
                      // just for this button.
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                    ),
                    icon: const Icon(Icons.download),
                    label: const Text('Export CSV'),
                  ),
                ),
                const SizedBox(height: 16),
                if (report.items.isEmpty)
                  const Text('No paid items in this date range.')
                else
                  PanelCard(
                    title: 'Paid items',
                    flushList: compact,
                    child: compact
                        ? _paidItemsCompactList(report.items, currencySymbol)
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('Item')),
                                DataColumn(label: Text('Platform')),
                                DataColumn(
                                  label: Text('Revenue'),
                                  numeric: true,
                                ),
                                DataColumn(label: Text('Cost'), numeric: true),
                                DataColumn(label: Text('Fees'), numeric: true),
                                DataColumn(
                                  label: Text('Shipping'),
                                  numeric: true,
                                ),
                                DataColumn(label: Text('Paid')),
                              ],
                              rows: [
                                for (final i in report.items)
                                  DataRow(
                                    cells: [
                                      DataCell(
                                        Text(i['name'] as String? ?? ''),
                                      ),
                                      DataCell(
                                        Text(i['sold_on'] as String? ?? ''),
                                      ),
                                      DataCell(
                                        Text(
                                          formatCurrency(
                                            currencySymbol,
                                            (i['sale_price'] as num?)
                                                ?.toDouble(),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          formatCurrency(
                                            currencySymbol,
                                            (i['cost_price'] as num?)
                                                ?.toDouble(),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          formatCurrency(
                                            currencySymbol,
                                            (i['fees'] as num?)?.toDouble(),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          formatCurrency(
                                            currencySymbol,
                                            (i['shipping_cost'] as num?)
                                                ?.toDouble(),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          formatDate(
                                            i['paid_date'] as String?,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _metric(String label, String value) {
    return SizedBox(
      width: 130,
      child: LabeledValue(
        label: label,
        child: Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  /// Below [Breakpoints.stackedTable], the 7-column breakdown table doesn't
  /// fit a phone screen - one card per tax-year/quarter instead, with its
  /// metrics wrapping onto as many lines as the screen needs. Each row pads
  /// itself (rather than the whole list sharing one outer padding) so the
  /// dividers between rows - see [dividedList] - reach the full width of
  /// the enclosing [PanelCard].
  Widget _quarterlyCompactList(
    List<Map<String, dynamic>> quarters,
    String currencySymbol,
  ) {
    return Column(
      children: dividedList([
        for (final q in quarters)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${q['tax_year']} · ${q['quarter']}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _metric(
                      'Revenue',
                      formatCurrency(
                        currencySymbol,
                        (q['revenue'] as num?)?.toDouble(),
                      ),
                    ),
                    _metric(
                      'Expenses',
                      formatCurrency(
                        currencySymbol,
                        (q['expenses_total'] as num?)?.toDouble(),
                      ),
                    ),
                    _metric(
                      'Return shipping',
                      formatCurrency(
                        currencySymbol,
                        (q['return_shipping_total'] as num?)?.toDouble(),
                      ),
                    ),
                    _metric(
                      'Profit',
                      formatCurrency(
                        currencySymbol,
                        (q['profit'] as num?)?.toDouble(),
                      ),
                    ),
                    _metric('Sales', '${q['count']}'),
                  ],
                ),
              ],
            ),
          ),
      ]),
    );
  }

  /// Same idea as [_quarterlyCompactList], for the per-item paid-transactions
  /// table.
  Widget _paidItemsCompactList(
    List<Map<String, dynamic>> items,
    String currencySymbol,
  ) {
    return Column(
      children: dividedList([
        for (final i in items)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        i['name'] as String? ?? '',
                        style: Theme.of(context).textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      i['sold_on'] as String? ?? '',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _metric(
                      'Revenue',
                      formatCurrency(
                        currencySymbol,
                        (i['sale_price'] as num?)?.toDouble(),
                      ),
                    ),
                    _metric(
                      'Cost',
                      formatCurrency(
                        currencySymbol,
                        (i['cost_price'] as num?)?.toDouble(),
                      ),
                    ),
                    _metric(
                      'Fees',
                      formatCurrency(
                        currencySymbol,
                        (i['fees'] as num?)?.toDouble(),
                      ),
                    ),
                    _metric(
                      'Shipping',
                      formatCurrency(
                        currencySymbol,
                        (i['shipping_cost'] as num?)?.toDouble(),
                      ),
                    ),
                    _metric('Paid', formatDate(i['paid_date'] as String?)),
                  ],
                ),
              ],
            ),
          ),
      ]),
    );
  }
}
