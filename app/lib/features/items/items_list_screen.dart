import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/theme.dart';
import '../../app/widgets/divided_list.dart';
import '../../app/widgets/pipeline_bar.dart';
import '../../app/widgets/responsive.dart';
import '../../app/widgets/status_badge.dart';
import '../../app/widgets/sync_status_dot.dart';
import '../../data/remote/api_exception.dart';
import '../../data/remote/items_api.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/repositories/items_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/app_settings.dart';
import '../../domain/item.dart';
import '../../domain/pipeline.dart';
import 'missing_fields_dialog.dart';
import 'price_check_dialog.dart';

const _pipelineOrder = ['List', 'Sold', 'Return', 'Refund'];

/// Mirrors `SECTION_LABELS` in `stc-old-frontend/static/js/state.js` - the
/// plural display label shown in each collapsible section's header (the
/// underlying `primary_status` values are singular nouns; these are just UI
/// copy).
const _sectionLabels = {
  'List': 'Listings',
  'Sold': 'Sold',
  'Return': 'Returns',
  'Refund': 'Refunds',
};

enum _SortField { name, price, profit, status, pipeline }

/// Fraction of an item's pipeline that's done (0 = just started, 1 = last
/// step or no linear pipeline at all - Refund and Return branch endpoints
/// have no happy-path sequence, so they sort as "complete"/last).
double _pipelineCompleteness(Item item) {
  final segments = pipelineSegments(item.primaryStatus, item.subStatus);
  if (segments.isEmpty) return 1;
  final done = segments.where((s) => s == PipelineSegmentState.done).length;
  final hasCurrent = segments.contains(PipelineSegmentState.current);
  return (done + (hasCurrent ? 0.5 : 0)) / segments.length;
}

class ItemsListScreen extends ConsumerStatefulWidget {
  const ItemsListScreen({super.key});

  @override
  ConsumerState<ItemsListScreen> createState() => _ItemsListScreenState();
}

class _ItemsListScreenState extends ConsumerState<ItemsListScreen> {
  final Set<int> _selectedLocalIds = {};

  // Mirrors `inventorySections` in state.js - one collapsible panel per
  // pipeline section, all starting expanded.
  final Map<String, bool> _sectionExpanded = {
    'List': true,
    'Sold': true,
    'Return': true,
    'Refund': true,
  };

  // Archived items are hidden by default (they're just visual clutter once
  // there are more than a few) and can be toggled back on per section from
  // that section's own overflow menu.
  final Map<String, bool> _showArchivedByStatus = {};

  bool _searchMode = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Per-section sort - defaults to null, which means "least complete
  // pipeline first" (see `_pipelineCompleteness`), so working down a
  // section from the top means working toward completion.
  final Map<String, _SortField?> _sectionSortField = {};
  final Map<String, bool> _sectionSortAscending = {};

  bool get _selectionMode => _selectedLocalIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _syncOnOpen();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searchMode = true);
  }

  void _closeSearch() {
    setState(() {
      _searchMode = false;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _setSort(String status, _SortField field) {
    setState(() {
      final currentField = _sectionSortField[status];
      final currentAscending = _sectionSortAscending[status] ?? true;
      if (currentField == field) {
        _sectionSortAscending[status] = !currentAscending;
      } else {
        _sectionSortField[status] = field;
        _sectionSortAscending[status] = true;
      }
    });
  }

  List<Item> _sortedItems(String status, List<Item> items) {
    final field = _sectionSortField[status];
    final ascending = _sectionSortAscending[status] ?? true;
    final indexed = items.asMap().entries.toList();
    indexed.sort((a, b) {
      var cmp = switch (field) {
        _SortField.name => a.value.name.toLowerCase().compareTo(
          b.value.name.toLowerCase(),
        ),
        _SortField.price => a.value.salePrice.compareTo(b.value.salePrice),
        _SortField.profit => a.value.profit.compareTo(b.value.profit),
        _SortField.status => a.value.subStatus.compareTo(b.value.subStatus),
        _SortField.pipeline ||
        null => _pipelineCompleteness(
          a.value,
        ).compareTo(_pipelineCompleteness(b.value)),
      };
      if (cmp == 0) cmp = a.key.compareTo(b.key);
      return ascending ? cmp : -cmp;
    });
    return [for (final entry in indexed) entry.value];
  }

  // Best-effort sync when the Inventory screen opens: drains any pending
  // outbox entries (so freshly-created items pick up a serverId) and pulls
  // the latest server state. This covers the common "open the Inventory
  // tab" case only. Nothing else in the app triggers a sync yet - true
  // background/periodic/connectivity-triggered sync remains a documented
  // future increment (see this project's phased-plan pattern), not
  // something this fix takes on. Offline is an expected, non-error state
  // here, so failures are swallowed rather than surfaced to the user.
  Future<void> _syncOnOpen() async {
    final repo = ref.read(itemsRepositoryProvider);
    try {
      await repo.syncNow();
      await repo.pullFromServer();
    } catch (e) {
      // Ignored - see comment above (offline is expected, not an error).
      // Still logged so a genuine, non-offline failure (e.g. an API
      // contract mismatch) isn't completely invisible during development.
      debugPrint('Items sync-on-open failed: $e');
    }
  }

  void _toggleSelection(int localId) {
    setState(() {
      if (_selectedLocalIds.contains(localId)) {
        _selectedLocalIds.remove(localId);
      } else {
        _selectedLocalIds.add(localId);
      }
    });
  }

  Future<void> _advance(int localId) async {
    final repo = ref.read(itemsRepositoryProvider);
    try {
      await repo.advanceItem(localId);
    } on MissingFieldsException catch (e) {
      if (!mounted) return;
      final filled = await showMissingFieldsDialog(context, e.missingFields);
      if (filled == null) return;
      await repo.advanceItem(localId, fields: filled);
    } on ItemNotSyncedException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "This item hasn't synced yet - check your connection and try again.",
          ),
        ),
      );
    }
  }

  Future<void> _markSelectedPacked(List<Item> allItems) async {
    final serverIds = allItems
        .where(
          (i) => _selectedLocalIds.contains(i.localId) && i.serverId != null,
        )
        .map((i) => i.serverId!)
        .toList();
    await ref.read(itemsRepositoryProvider).batchUpdate(serverIds, {
      'packed': true,
    });
    await ref.read(itemsRepositoryProvider).syncNow();
    setState(_selectedLocalIds.clear);
  }

  /// The Inventory tab's "Import CSV" button - mirrors
  /// `handleImportFileSelected` in `stc-old-frontend/static/js/inventory.js`:
  /// pick a `.csv` file, POST its raw text to `POST /items/import`, then
  /// show the created/skipped summary.
  Future<void> _importCsv() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );
    final bytes = picked?.files.single.bytes;
    if (bytes == null) return;

    Map<String, dynamic> result;
    try {
      result = await ref
          .read(itemsRepositoryProvider)
          .importCsv(utf8.decode(bytes));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _ImportResultsDialog(result: result),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(itemsListProvider);
    final settings = ref.watch(settingsRepositoryProvider).value;
    final statsAsync = ref.watch(dashboardRepositoryProvider);
    final staleIds =
        statsAsync.value?.staleItems.map((i) => i['id'] as int).toSet() ??
        const <int>{};
    final overdueIds =
        statsAsync.value?.overduePayments.map((i) => i['id'] as int).toSet() ??
        const <int>{};
    final returnOverdueIds =
        statsAsync.value?.overdueReturns.map((i) => i['id'] as int).toSet() ??
        const <int>{};

    return AppScaffold(
      title: _searchMode
          ? TextField(
              key: const Key('items-search-field'),
              controller: _searchController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search items…',
                border: InputBorder.none,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            )
          : _selectionMode
          ? Text('${_selectedLocalIds.length} selected')
          : null,
      leading: _searchMode
          ? IconButton(
              key: const Key('items-search-close-button'),
              icon: const Icon(Icons.arrow_back),
              onPressed: _closeSearch,
            )
          : _selectionMode
          ? IconButton(
              key: const Key('items-selection-cancel-button'),
              icon: const Icon(Icons.close),
              onPressed: () => setState(_selectedLocalIds.clear),
            )
          : null,
      actions: _searchMode
          ? [
              if (_searchQuery.isNotEmpty)
                IconButton(
                  key: const Key('items-search-clear-button'),
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                  }),
                ),
            ]
          : _selectionMode
          ? null
          : [
              IconButton(
                key: const Key('items-search-button'),
                icon: const Icon(Icons.search),
                tooltip: 'Search items',
                onPressed: _openSearch,
              ),
              IconButton(
                key: const Key('items-import-csv-button'),
                icon: const Icon(Icons.upload_file_outlined),
                tooltip: 'Import CSV',
                onPressed: _importCsv,
              ),
            ],
      floatingActionButton: _selectionMode
          ? null
          : FloatingActionButton(
              key: const Key('items-add-button'),
              onPressed: () => context.push('/items/new'),
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: _selectionMode
          ? BottomAppBar(
              child: Row(
                children: [
                  TextButton(
                    key: const Key('items-batch-mark-packed-button'),
                    onPressed: () =>
                        _markSelectedPacked(itemsAsync.value ?? const []),
                    child: const Text('Mark packed'),
                  ),
                ],
              ),
            )
          : null,
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No items yet.'));
          }

          final query = _searchQuery.trim().toLowerCase();
          // While searching, look across every item (archived included) so
          // a hidden archived item is still findable; otherwise, each
          // section hides its own archived items unless that section's
          // "Show archived items" toggle is on.
          final visibleItems = items.where((item) {
            if (query.isNotEmpty) {
              return item.name.toLowerCase().contains(query);
            }
            return (_showArchivedByStatus[item.primaryStatus] ?? false) ||
                !item.archived;
          }).toList();

          final byStatus = <String, List<Item>>{};
          for (final item in visibleItems) {
            byStatus.putIfAbsent(item.primaryStatus, () => []).add(item);
          }
          final hiddenArchivedByStatus = <String, int>{};
          if (query.isEmpty) {
            for (final item in items) {
              if (item.archived &&
                  !(_showArchivedByStatus[item.primaryStatus] ?? false)) {
                hiddenArchivedByStatus[item.primaryStatus] =
                    (hiddenArchivedByStatus[item.primaryStatus] ?? 0) + 1;
              }
            }
          }
          // All four pipeline sections always show, even a "0 Items" one -
          // otherwise there'd be no way to reach a section's overflow menu
          // (and its "Show archived items" toggle) once every item in it
          // is archived. Search is the one exception: it narrows sections
          // down to whichever actually contain a match.
          final sections = query.isNotEmpty
              ? _pipelineOrder.where(byStatus.containsKey).toList()
              : _pipelineOrder;

          if (sections.isEmpty) {
            return Center(
              child: Text(
                query.isNotEmpty
                    ? 'No items match "${_searchQuery.trim()}".'
                    : 'No items yet.',
              ),
            );
          }

          final compact =
              MediaQuery.sizeOf(context).width < Breakpoints.stackedTable;

          return BoundedContent(
            width: ContentWidth.wide,
            child: ListView(
              children: [
                for (final status in sections)
                  _buildSection(
                    context,
                    status: status,
                    items: byStatus[status] ?? const [],
                    hiddenArchivedCount: hiddenArchivedByStatus[status] ?? 0,
                    settings: settings,
                    staleIds: staleIds,
                    overdueIds: overdueIds,
                    returnOverdueIds: returnOverdueIds,
                    compact: compact,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// One collapsible panel per pipeline section (List/Sold/Return/Refund) -
  /// mirrors `renderSection()` in `stc-old-frontend/static/js/inventory.js`:
  /// a header (chevron + "{label} - N Items", tap to expand/collapse) and,
  /// when expanded, a column-header row followed by that section's rows.
  Widget _buildSection(
    BuildContext context, {
    required String status,
    required List<Item> items,
    required int hiddenArchivedCount,
    required AppSettings? settings,
    required Set<int> staleIds,
    required Set<int> overdueIds,
    required Set<int> returnOverdueIds,
    required bool compact,
  }) {
    // A section with nothing in it has nothing to show, so it's forced
    // collapsed and its header stops being tappable - there's no point
    // expanding an empty panel, and leaving it clickable just invites a
    // confusing "I expanded it but there's nothing here" moment. It
    // becomes expandable again the moment it actually has items, whether
    // that's a real item moving in or archived items being switched back
    // on via the section's own overflow menu.
    final hasItems = items.isNotEmpty;
    final expanded = hasItems && (_sectionExpanded[status] ?? true);
    final colors = appColorsOf(context);
    final isRefund = status == 'Refund';
    final sortField = _sectionSortField[status];
    final sortAscending = _sectionSortAscending[status] ?? true;
    final sortedItems = _sortedItems(status, items);

    Widget columnHeader(String label, _SortField field, {int flex = 1}) {
      final active = (sortField ?? _SortField.pipeline) == field;
      return Expanded(
        flex: flex,
        child: InkWell(
          key: Key('items-sort-$status-${field.name}'),
          onTap: () => _setSort(status, field),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: active ? colors.t1 : colors.t3,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (active)
                Icon(
                  sortAscending ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  size: 16,
                  color: colors.t2,
                ),
            ],
          ),
        ),
      );
    }

    String sortFieldLabel(_SortField field) => switch (field) {
      _SortField.name => 'Name',
      _SortField.price => 'Price',
      _SortField.profit => isRefund ? 'Reimbursed' : 'Profit',
      _SortField.status => 'Status',
      _SortField.pipeline => 'Pipeline',
    };

    // Compact stand-in for the column-header row: there's no room for five
    // tappable column labels on a narrow screen (they end up truncated to
    // things like "PROF..."), so this collapses sorting into one dropdown
    // plus a direction toggle instead.
    Widget sortBar() {
      return Row(
        children: [
          Icon(Icons.sort, size: 14, color: colors.t3),
          const SizedBox(width: 6),
          DropdownButton<_SortField>(
            key: Key('items-sort-$status-field'),
            value: sortField ?? _SortField.pipeline,
            isDense: true,
            underline: const SizedBox.shrink(),
            icon: Icon(Icons.arrow_drop_down, size: 18, color: colors.t3),
            dropdownColor: colors.bg3,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.t1,
            ),
            onChanged: (field) {
              if (field != null) _setSort(status, field);
            },
            items: [
              for (final field in _SortField.values)
                DropdownMenuItem(
                  value: field,
                  child: Text(sortFieldLabel(field)),
                ),
            ],
          ),
          const Spacer(),
          InkWell(
            key: Key('items-sort-$status-direction'),
            onTap: () => setState(
              () => _sectionSortAscending[status] = !sortAscending,
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                size: 16,
                color: colors.t2,
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      decoration: BoxDecoration(
        color: colors.bg2,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    key: Key('items-section-$status'),
                    onTap: hasItems
                        ? () => setState(
                            () => _sectionExpanded[status] = !expanded,
                          )
                        : null,
                    child: Row(
                      children: [
                        Icon(
                          expanded
                              ? Icons.keyboard_arrow_down
                              : Icons.chevron_right,
                          size: 18,
                          color: hasItems ? colors.t3 : colors.t3.withValues(alpha: 0.4),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            hiddenArchivedCount > 0
                                ? '${_sectionLabels[status] ?? status} - '
                                      '${items.length} Items '
                                      '(Archive: $hiddenArchivedCount)'
                                : '${_sectionLabels[status] ?? status} - '
                                      '${items.length} Items',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: colors.t1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  key: Key('items-section-menu-$status'),
                  icon: Icon(Icons.more_vert, size: 18, color: colors.t3),
                  color: colors.bg3,
                  surfaceTintColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: colors.border),
                  ),
                  itemBuilder: (context) {
                    final showingArchived =
                        _showArchivedByStatus[status] ?? false;

                    Widget menuRow(IconData icon, String label) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 18, color: colors.t2),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              label,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.t1,
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    return [
                      PopupMenuItem<String>(
                        key: Key('items-menu-toggle-archived-$status'),
                        value: 'toggle_archived',
                        child: menuRow(
                          showingArchived
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          showingArchived
                              ? 'Hide archived items'
                              : 'Show archived items',
                        ),
                      ),
                      PopupMenuDivider(height: 1, color: colors.border),
                      PopupMenuItem<String>(
                        key: Key('items-menu-reset-sort-$status'),
                        value: 'reset_sort',
                        child: menuRow(
                          Icons.restart_alt,
                          'Reset sort (pipeline progress)',
                        ),
                      ),
                    ];
                  },
                  onSelected: (value) {
                    switch (value) {
                      case 'toggle_archived':
                        setState(
                          () => _showArchivedByStatus[status] =
                              !(_showArchivedByStatus[status] ?? false),
                        );
                        break;
                      case 'reset_sort':
                        setState(() {
                          _sectionSortField.remove(status);
                          _sectionSortAscending.remove(status);
                        });
                        break;
                    }
                  },
                ),
              ],
            ),
          ),
          if (expanded) ...[
            Padding(
              // Matches _ItemRow's own Padding (horizontal: 12) exactly -
              // otherwise the header labels drift a couple pixels left/right
              // of the columns they're meant to sit above.
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: compact
                  ? sortBar()
                  : Row(
                      children: [
                        columnHeader('Item', _SortField.name, flex: 3),
                        columnHeader('Price', _SortField.price),
                        columnHeader(
                          isRefund ? 'Reimbursed' : 'Profit',
                          _SortField.profit,
                        ),
                        columnHeader('Status', _SortField.status, flex: 2),
                        columnHeader(
                          'Pipeline',
                          _SortField.pipeline,
                          flex: 2,
                        ),
                      ],
                    ),
            ),
            Divider(height: 1, color: colors.border),
            // dividedList() puts a flush hairline between each item - see
            // its doc comment for why that's the shared pattern instead of
            // an ad hoc index loop per screen.
            ...dividedList([
              for (final item in sortedItems)
                _ItemRow(
                  item: item,
                  selectionMode: _selectionMode,
                  selected: _selectedLocalIds.contains(item.localId),
                  isStale:
                      item.serverId != null &&
                      staleIds.contains(item.serverId),
                  isOverdue:
                      item.serverId != null &&
                      overdueIds.contains(item.serverId),
                  isReturnOverdue:
                      item.serverId != null &&
                      returnOverdueIds.contains(item.serverId),
                  settings: settings,
                  compact: compact,
                  onTap: () => _selectionMode
                      ? _toggleSelection(item.localId)
                      : context.push('/items/${item.localId}/edit'),
                  onLongPress: () => _toggleSelection(item.localId),
                  onToggleSelect: () => _toggleSelection(item.localId),
                  onAdvance: () => _advance(item.localId),
                ),
            ]),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.selectionMode,
    required this.selected,
    required this.isStale,
    required this.isOverdue,
    required this.isReturnOverdue,
    required this.settings,
    required this.compact,
    required this.onTap,
    required this.onLongPress,
    required this.onToggleSelect,
    required this.onAdvance,
  });

  final Item item;
  final bool selectionMode;
  final bool selected;
  final bool isStale;
  final bool isOverdue;
  final bool isReturnOverdue;
  final AppSettings? settings;
  // Below _compactBreakpoint, the 5-column table layout (Item / Price /
  // Profit / Status / Pipeline) doesn't have room to breathe - column
  // headers truncate to "PROF..." and values crowd together. Compact
  // swaps that row for a two-line card: name + status on top, then
  // amounts and pipeline/sync on their own line.
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggleSelect;
  final VoidCallback onAdvance;

  String get _currencySymbol => settings?.currencySymbol ?? '£';

  bool _platformIsStale(Map<String, dynamic> entry) {
    if (settings?.deadstockEnabled != true) return false;
    final anchor = item.subStatus == 'Reduced' && item.reducedAt.isNotEmpty
        ? item.reducedAt
        : entry['date'] as String?;
    if (anchor == null || anchor.isEmpty) return false;
    final anchorDate = DateTime.tryParse(
      anchor.length <= 10 ? anchor : anchor.replaceFirst(' ', 'T'),
    );
    if (anchorDate == null) return false;
    final days = DateTime.now().difference(anchorDate).inHours / 24;
    return days >= (settings?.deadstockDays ?? 14);
  }

  Future<void> _copyLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final segments = pipelineSegments(item.primaryStatus, item.subStatus);
    final showAdvance = canAdvance(item.primaryStatus, item.subStatus);
    final isRefund = item.primaryStatus == 'Refund';
    final profit = item.profit;
    final showPackPhotoIcons = isPreShip(item.primaryStatus, item.subStatus);
    final closesAt =
        item.subStatus == 'Pending payment' && item.statusDate.isNotEmpty
        ? dueDeadline(item.statusDate)
        : null;
    final countdown = closesAt != null ? countdownText(closesAt) : null;

    final priceText = formatCurrency(_currencySymbol, item.salePrice);
    final profitText = isRefund
        ? formatCurrency(_currencySymbol, item.reimbursedAmount)
        : (item.salePrice > 0
              ? formatCurrency(_currencySymbol, profit)
              : '-');
    final profitColor =
        (isRefund ? item.reimbursedAmount < item.salePrice : profit < 0)
        ? colors.red
        : colors.green;

    Widget nameAndIcons() => Row(
      children: [
        if (selectionMode)
          Checkbox(
            key: Key('items-select-${item.localId}'),
            value: selected,
            onChanged: (_) => onToggleSelect(),
          ),
        Flexible(
          child: Text(
            item.name,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: item.archived ? colors.t3 : colors.t1,
            ),
          ),
        ),
        if (item.archived)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Icon(Icons.archive_outlined, size: 14, color: colors.t3),
          ),
        if (showPackPhotoIcons && item.packed)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 14,
              color: colors.t3,
            ),
          ),
        if (showPackPhotoIcons && item.hasPhotos)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Icon(
              Icons.photo_camera_outlined,
              size: 14,
              color: colors.t3,
            ),
          ),
      ],
    );

    Widget pipelineAndSync() => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: PipelineBar(segments: segments)),
        if (showAdvance)
          IconButton(
            key: Key('items-advance-${item.localId}'),
            icon: const Icon(Icons.arrow_forward, size: 16),
            onPressed: onAdvance,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            visualDensity: VisualDensity.compact,
          ),
        const SizedBox(width: 6),
        SyncStatusDot(
          key: Key('items-sync-status-${item.localId}'),
          status: item.syncStatus,
        ),
      ],
    );

    Widget amountBlock(String label, String value, Color color) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 9,
            color: colors.t3,
            letterSpacing: 0.4,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(value, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
      ],
    );

    final headerRow = compact
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: nameAndIcons()),
              if (!selectionMode) ...[
                const SizedBox(width: 8),
                StatusBadge(
                  primaryStatus: item.primaryStatus,
                  subStatus: item.subStatus,
                ),
              ],
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Same flex ratios as the section's column-header row
              // (Item 3 / Price 1 / Profit 1 / Status 2 / Pipeline 2) -
              // otherwise the values drift out from under their labels
              // the moment any column's content is a different width.
              Expanded(flex: 3, child: nameAndIcons()),
              if (!selectionMode) ...[
                Expanded(
                  flex: 1,
                  child: InkWell(
                    onTap: () => showPriceCheckDialog(
                      context,
                      itemName: item.name,
                      priceCheckLinks: settings?.priceCheckLinks ?? const [],
                    ),
                    child: Text(
                      priceText,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.t1,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    profitText,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: profitColor,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  // Align, not a bare child: Expanded gives its child a
                  // *tight* width (forced to fill the whole column), and
                  // StatusBadge's Container has no minimum-size opinion
                  // of its own - without this it stretches into one long
                  // pill spanning the entire column instead of a small
                  // badge sized to its text.
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: StatusBadge(
                      primaryStatus: item.primaryStatus,
                      subStatus: item.subStatus,
                    ),
                  ),
                ),
                Expanded(flex: 2, child: pipelineAndSync()),
              ],
            ],
          );

    final amountsRow = compact && !selectionMode
        ? Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () => showPriceCheckDialog(
                    context,
                    itemName: item.name,
                    priceCheckLinks: settings?.priceCheckLinks ?? const [],
                  ),
                  child: amountBlock('Price', priceText, colors.t1),
                ),
                const SizedBox(width: 16),
                amountBlock(
                  isRefund ? 'Reimbursed' : 'Profit',
                  profitText,
                  profitColor,
                ),
                const Spacer(),
                pipelineAndSync(),
              ],
            ),
          )
        : const SizedBox.shrink();

    return Container(
      key: Key('items-item-${item.localId}'),
      decoration: BoxDecoration(
        color: selected ? colors.bg3 : null,
        border: Border(
          left: BorderSide(
            color: isOverdue || isReturnOverdue
                ? colors.red
                : isStale
                ? colors.amber
                : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headerRow,
              amountsRow,
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final entry in item.listedOn)
                    _platformTag(context, colors, entry),
                  if (item.soldOn.isNotEmpty)
                    _tag(
                      context,
                      'Sold: ${item.soldOn}',
                      border: colors.green,
                      color: colors.green,
                    ),
                  if (item.buyerName.isNotEmpty)
                    Text(
                      item.buyerName,
                      style: TextStyle(color: colors.t3, fontSize: 11),
                    ),
                  if (item.trackingRef.isNotEmpty &&
                      item.primaryStatus != 'Return')
                    Text(
                      '📦 ${item.trackingRef}',
                      style: TextStyle(color: colors.t3, fontSize: 11),
                    ),
                  if (item.primaryStatus == 'Return' &&
                      item.returnTrackingRef.isNotEmpty)
                    Text(
                      '📦 Return: ${item.returnTrackingRef}',
                      style: TextStyle(color: colors.t3, fontSize: 11),
                    ),
                  if (item.statusDate.isNotEmpty &&
                      item.subStatus == 'Pending payment')
                    Text(
                      'Due ${formatDue(item.statusDate)}',
                      style: TextStyle(color: colors.amber, fontSize: 11),
                    ),
                  if (item.paidDate.isNotEmpty && item.subStatus == 'Paid')
                    Text(
                      'Paid ${formatDate(item.paidDate)}',
                      style: TextStyle(color: colors.green, fontSize: 11),
                    ),
                  if (item.reimbursed)
                    Text(
                      'Reimbursed ${formatCurrency(_currencySymbol, item.reimbursedAmount)}',
                      style: TextStyle(color: colors.cyan, fontSize: 11),
                    ),
                  if (item.subStatus == 'Partial refund' &&
                      item.refundAmount > 0)
                    Text(
                      'Refunded ${formatCurrency(_currencySymbol, item.refundAmount)}',
                      style: TextStyle(color: colors.red, fontSize: 11),
                    ),
                  if (item.subStatus == 'Pending payment' &&
                      item.statusDate.isNotEmpty)
                    Text(
                      countdown != null
                          ? 'Dispute window closes in $countdown'
                          : 'Dispute window closed',
                      style: TextStyle(
                        color: countdown != null ? colors.cyan : colors.amber,
                        fontSize: 11,
                      ),
                    ),
                  if (item.primaryStatus == 'Return' &&
                      ['Label sent', 'In transit'].contains(item.subStatus) &&
                      item.statusDate.isNotEmpty)
                    Text(
                      isReturnOverdue
                          ? 'Return overdue (due ${formatDue(item.statusDate)})'
                          : 'Return due ${formatDue(item.statusDate)}',
                      style: TextStyle(
                        color: isReturnOverdue ? colors.red : colors.amber,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tag(
    BuildContext context,
    String label, {
    required Color border,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 10)),
    );
  }

  Widget _platformTag(
    BuildContext context,
    AppColors colors,
    Map<String, dynamic> entry,
  ) {
    final platform = entry['platform'] as String? ?? '';
    final url = entry['url'] as String? ?? '';
    final date = entry['date'] as String?;
    final stale = _platformIsStale(entry);
    final borderColor = stale ? colors.amber : colors.border;
    final textColor = stale ? colors.amber : colors.t2;

    if (url.isEmpty) {
      final label = date != null && date.isNotEmpty
          ? '$platform (${formatDate(date)})'
          : platform;
      return _tag(context, label, border: borderColor, color: textColor);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () =>
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
            child: Text(
              '$platform ↗',
              style: TextStyle(color: textColor, fontSize: 10),
            ),
          ),
          InkWell(
            onTap: () => _copyLink(url),
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(Icons.copy, size: 10, color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// Summarizes a CSV import's `{created, skipped}` response - mirrors
/// `openImportResultsModal` in `stc-old-frontend/static/js/inventory.js`.
class _ImportResultsDialog extends StatelessWidget {
  const _ImportResultsDialog({required this.result});

  final Map<String, dynamic> result;

  @override
  Widget build(BuildContext context) {
    final created = result['created'] as int? ?? 0;
    final skipped = (result['skipped'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

    return AlertDialog(
      key: const Key('items-import-results-dialog'),
      title: const Text('Import results'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$created item(s) created.'),
            if (skipped.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                '${skipped.length} row(s) skipped:',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final s in skipped)
                      Text('Row ${s['row']}: ${s['reason']}'),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    );
  }
}
