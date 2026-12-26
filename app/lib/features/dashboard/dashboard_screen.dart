import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/widgets/divided_list.dart';
import '../../app/widgets/monthly_bar_chart.dart';
import '../../app/widgets/panel_card.dart';
import '../../app/widgets/responsive.dart';
import '../../app/widgets/stat_card.dart';
import '../../data/remote/api_exception.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../domain/dashboard_stats.dart';
import '../../data/repositories/items_repository.dart';
import '../../data/repositories/settings_repository.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _trendMode = 'revenue';

  void _openItemByServerId(int serverId) {
    final items = ref.read(itemsListProvider).value ?? const [];
    for (final item in items) {
      if (item.serverId == serverId) {
        context.push('/items/${item.localId}/edit');
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(dashboardRepositoryProvider);
    final currencySymbol =
        ref.watch(settingsRepositoryProvider).value?.currencySymbol ?? '£';

    return AppScaffold(
      actions: [
        IconButton(
          key: const Key('dashboard-refresh-button'),
          icon: const Icon(Icons.refresh),
          onPressed: () =>
              ref.read(dashboardRepositoryProvider.notifier).refresh(),
        ),
      ],
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            error is ApiException ? error.message : 'Something went wrong.',
          ),
        ),
        data: (stats) {
          final isStale =
              DateTime.now().difference(stats.fetchedAt) >
              const Duration(minutes: 2);
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(dashboardRepositoryProvider.notifier).refresh(),
            child: BoundedContent(
              width: ContentWidth.wide,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (isStale)
                    Container(
                      key: const Key('dashboard-offline-banner'),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Offline - last updated ${_ago(stats.fetchedAt)}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  StatList(
                    cards: [
                      StatCard(
                        label: 'Paid',
                        value: formatCurrency(currencySymbol, stats.paidTotal),
                        subtitle:
                            '${formatCurrency(currencySymbol, stats.paidProfit)} profit from ${stats.paidCount} sales',
                        accent: Colors.green,
                      ),
                      StatCard(
                        label: 'Pending payment',
                        value: formatCurrency(
                          currencySymbol,
                          stats.pendingTotal,
                        ),
                        subtitle: '${stats.pendingCount} items awaiting funds',
                        accent: Colors.amber,
                      ),
                      StatCard(
                        label: 'Listed',
                        value: formatCurrency(
                          currencySymbol,
                          stats.listedTotal,
                        ),
                        subtitle: '${stats.listedCount} active listings',
                        accent: Colors.cyan,
                      ),
                      StatCard(
                        label: 'Returns',
                        value: '${stats.returnCount}',
                        subtitle: 'in progress or resolved',
                        accent: Colors.amber,
                      ),
                      StatCard(
                        label: 'Refunds',
                        value: '${stats.refundedCount}',
                        subtitle:
                            '${formatCurrency(currencySymbol, stats.reimbursedTotal)} reimbursed · ${formatCurrency(currencySymbol, stats.unreimbursedTotal)} lost',
                        accent: Colors.red,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PanelCard(
                    key: const Key('dashboard-todo-panel'),
                    title: 'To-Do',
                    flushList: true,
                    child: _todoList(stats),
                  ),
                  const SizedBox(height: 12),
                  PanelCard(
                    key: const Key('dashboard-upcoming-panel'),
                    title: 'Up and Coming',
                    flushList: true,
                    child: _upcomingList(context, stats, currencySymbol),
                  ),
                  const SizedBox(height: 12),
                  PanelCard(
                    key: const Key('dashboard-listed-panel'),
                    title: 'Active Items',
                    flushList: true,
                    child: _listedList(context, stats, currencySymbol),
                  ),
                  if (stats.monthlyTrend.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    PanelCard(
                      key: const Key('dashboard-trend-panel'),
                      title: 'Earnings by month',
                      trailing: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'revenue',
                            label: Text('Revenue'),
                          ),
                          ButtonSegment(value: 'profit', label: Text('Profit')),
                        ],
                        selected: {_trendMode},
                        onSelectionChanged: (s) =>
                            setState(() => _trendMode = s.first),
                      ),
                      child: MonthlyBarChart(
                        byMonth: {
                          for (final m in stats.monthlyTrend)
                            m['month'] as String:
                                (m[_trendMode] as num?)?.toDouble() ?? 0,
                        },
                        formatValue: (v) => formatCurrency(currencySymbol, v),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _todoList(DashboardStats stats) {
    final rows = [
      for (final i in stats.needsDescription) (i, 'Add description'),
      for (final i in stats.needsPhotos) (i, 'Take photos'),
      for (final i in stats.needsPacking) (i, 'Pack'),
    ];
    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Text('Nothing outstanding'),
      );
    }
    return Column(
      children: dividedList([
        for (final (item, tag) in rows)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            leading: const Icon(Icons.check_box_outline_blank, size: 18),
            title: Text(item['name'] as String? ?? ''),
            trailing: Text(tag, style: Theme.of(context).textTheme.labelSmall),
            onTap: () => _openItemByServerId(item['id'] as int),
          ),
      ]),
    );
  }

  Widget _upcomingList(
    BuildContext context,
    DashboardStats stats,
    String currencySymbol,
  ) {
    if (stats.upcomingDeadlines.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Text('Nothing due soon'),
      );
    }
    return Column(
      children: dividedList([
        for (final i in stats.upcomingDeadlines)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            title: Text(i['name'] as String? ?? ''),
            subtitle: Text(
              i['kind'] == 'payment'
                  ? (i['overdue'] == true
                        ? 'Payment overdue'
                        : 'Dispute window closes')
                  : (i['overdue'] == true ? 'Return overdue' : 'Return due'),
              style: TextStyle(
                color: i['overdue'] == true
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
            ),
            trailing: Text(
              formatCurrency(
                currencySymbol,
                (i['sale_price'] as num?)?.toDouble(),
              ),
            ),
            onTap: () => _openItemByServerId(i['id'] as int),
          ),
      ]),
    );
  }

  Widget _listedList(
    BuildContext context,
    DashboardStats stats,
    String currencySymbol,
  ) {
    if (stats.listedItems.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Text('Nothing listed'),
      );
    }
    return Column(
      children: dividedList([
        for (final i in stats.listedItems)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            tileColor: i['is_stale'] == true
                ? Theme.of(
                    context,
                  ).colorScheme.errorContainer.withValues(alpha: 0.3)
                : null,
            title: Text(i['name'] as String? ?? ''),
            subtitle: Text('${i['days_listed']}d listed'),
            trailing: Text(
              formatCurrency(
                currencySymbol,
                (i['sale_price'] as num?)?.toDouble(),
              ),
            ),
            onTap: () => _openItemByServerId(i['id'] as int),
          ),
      ]),
    );
  }

  String _ago(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
