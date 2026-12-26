import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/widgets/divided_list.dart';
import '../../app/widgets/labeled_value.dart';
import '../../app/widgets/responsive.dart';
import '../../data/repositories/settings_repository.dart';

/// Direct port of `stc-old-frontend/static/js/calculator.js`'s arithmetic to
/// Dart - see that file's extensive comments for the *why* behind each
/// rule (buyer-protection fees, the fee/postage "who covers it" toggles,
/// tiered eBay fee). Pure client-side scratchpad over already-loaded
/// settings: no API calls, no sync (design spec §4.7/11).
///
/// The results table doubles as the calculator: every platform's "You
/// net"/"Item total"/"Inc. postage" cell is directly editable. Editing a
/// cell solves for that platform's underlying item price and stores it as a
/// per-row override (see [_rowOverride]); editing the master price/mode at
/// the top always recomputes every row from scratch, clearing overrides.
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _PostageTier {
  const _PostageTier(this.label, this.price);
  final String label;
  final double price;
}

class _PostageGroup {
  const _PostageGroup(this.carrier, this.tiers);
  final String carrier;
  final Map<String, _PostageTier?> tiers;
}

const _quickCarriers = ['Evri', 'InPost', 'Royal Mail'];
const _evriSizeLabels = {
  'Small': '0-1kg (ParcelShop)',
  'Medium': '2-5kg (ParcelShop)',
  'Large': '5-10kg (ParcelShop)',
};

Map<String, _PostageTier?> _sizeTiersFor(
  String carrier,
  Map<String, double> sizes,
) {
  final tiers = <String, _PostageTier?>{
    'Small': null,
    'Medium': null,
    'Large': null,
  };
  for (final entry in sizes.entries) {
    if (RegExp('letter', caseSensitive: false).hasMatch(entry.key)) continue;
    for (final tier in tiers.keys.toList()) {
      if (RegExp(tier, caseSensitive: false).hasMatch(entry.key) &&
          (tiers[tier] == null || entry.value < tiers[tier]!.price)) {
        tiers[tier] = _PostageTier(entry.key, entry.value);
      }
    }
  }
  if (carrier == 'Evri' && tiers.values.every((t) => t == null)) {
    for (final entry in _evriSizeLabels.entries) {
      final price = sizes[entry.value];
      if (price != null) tiers[entry.key] = _PostageTier(entry.value, price);
    }
  }
  return tiers;
}

List<_PostageGroup> _quickPostageGroups(
  Map<String, Map<String, double>> rates,
) {
  return _quickCarriers
      .where(rates.containsKey)
      .map(
        (carrier) =>
            _PostageGroup(carrier, _sizeTiersFor(carrier, rates[carrier]!)),
      )
      .toList();
}

double _ebayBuyerProtectionFee(double itemPrice) {
  final p = itemPrice > 4000 ? 4000 : itemPrice;
  final tier1 = (p > 20 ? 20 : p) * 0.07;
  final tier2 = (((p > 300 ? 300 : p) - 20).clamp(0, double.infinity)) * 0.04;
  final tier3 = ((p - 300).clamp(0, double.infinity)) * 0.02;
  return tier1 + tier2 + tier3 + 0.10;
}

double _buyerProtectionFee(String platform, double itemPrice) {
  if (platform == 'Vinted') return itemPrice * 0.05 + 0.70;
  if (platform == 'eBay') return _ebayBuyerProtectionFee(itemPrice);
  return 0;
}

/// Inverse of `itemPrice + _buyerProtectionFee(platform, itemPrice)`, i.e.
/// given a target "item total" (item price + buyer protection fee), solves
/// for the underlying item price. Both fee curves are piecewise-linear and
/// monotonically increasing in item price, so each segment inverts directly
/// - no iteration needed, just picking the right segment by comparing
/// against the total *at* each breakpoint.
double _solveBuyerItemPriceFromItemTotal(String platform, double itemTotal) {
  if (platform == 'Vinted') {
    // total = x*1.05 + 0.70
    return ((itemTotal - 0.70) / 1.05).clamp(0, double.infinity);
  }
  if (platform == 'eBay') {
    final totalAt20 = 20 + _ebayBuyerProtectionFee(20); // 21.50
    final totalAt300 = 300 + _ebayBuyerProtectionFee(300); // 312.70
    final totalAt4000 = 4000 + _ebayBuyerProtectionFee(4000); // 4086.70
    if (itemTotal <= totalAt20) {
      // total = x*1.07 + 0.10
      return ((itemTotal - 0.10) / 1.07).clamp(0, double.infinity);
    }
    if (itemTotal <= totalAt300) {
      // total = x*1.04 + 0.70
      return ((itemTotal - 0.70) / 1.04).clamp(0, double.infinity);
    }
    if (itemTotal <= totalAt4000) {
      // total = x*1.02 + 6.70
      return ((itemTotal - 6.70) / 1.02).clamp(0, double.infinity);
    }
    // Above £4000 the fee is clamped flat at its £4000 value.
    return itemTotal - _ebayBuyerProtectionFee(4000);
  }
  return itemTotal.clamp(0, double.infinity);
}

double? _parseCurrencyInput(String raw) {
  final cleaned = raw.replaceAll(RegExp(r'[^0-9.\-]'), '');
  return double.tryParse(cleaned);
}

class _PlatformResultRow {
  const _PlatformResultRow({
    required this.platform,
    required this.note,
    required this.buyerItemPrice,
    required this.protection,
    required this.itemTotal,
    required this.buyerTotal,
    required this.finalNet,
    required this.examples,
  });
  final String platform;
  final String? note;
  final double buyerItemPrice;
  final double protection;
  final double itemTotal;
  final double buyerTotal;
  final double finalNet;
  final List<String> examples;
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final _priceController = TextEditingController();
  bool _coverFee = false;
  bool _coverPostage = false;
  double _postagePrice = 0;
  bool _advancedPostage = false;

  /// Platform -> manually-overridden item price, set whenever a cell in
  /// that platform's row is edited directly. Cleared whenever the master
  /// price/mode changes, so master edits always win over row edits.
  final _rowOverride = <String, double>{};

  final _cellControllers = <String, TextEditingController>{};
  final _cellFocusNodes = <String, FocusNode>{};

  @override
  void dispose() {
    _priceController.dispose();
    for (final c in _cellControllers.values) {
      c.dispose();
    }
    for (final f in _cellFocusNodes.values) {
      f.dispose();
    }
    super.dispose();
  }

  double get _price => double.tryParse(_priceController.text) ?? 0;

  void _commitCell(String platform, String column) {
    final controller = _cellControllers['$platform|$column'];
    if (controller == null) return;
    final typed = _parseCurrencyInput(controller.text);
    if (typed == null) {
      setState(() {}); // just re-sync the field back to its computed value
      return;
    }
    final pf =
        ref.read(settingsRepositoryProvider).value?.platformFees[platform] ??
        const {};
    final percent = ((pf['percent'] as num?) ?? 0) / 100;
    final fixed = (pf['fixed'] as num?)?.toDouble() ?? 0;

    double buyerItemPrice;
    switch (column) {
      case 'net':
        final net = _coverPostage ? typed + _postagePrice : typed;
        buyerItemPrice =
            (net + fixed) / (1 - percent).clamp(0.01, double.infinity);
      default: // 'itemTotal'
        buyerItemPrice = _solveBuyerItemPriceFromItemTotal(platform, typed);
    }
    setState(() {
      _rowOverride[platform] = buyerItemPrice.clamp(0, double.infinity);
    });
  }

  Widget _editableCell(
    String platform,
    String column,
    double value, {
    bool compact = false,
  }) {
    final currencySymbol =
        ref.watch(settingsRepositoryProvider).value?.currencySymbol ?? '£';
    final cellKey = '$platform|$column';
    final controller = _cellControllers.putIfAbsent(
      cellKey,
      TextEditingController.new,
    );
    final focusNode = _cellFocusNodes.putIfAbsent(cellKey, () {
      final node = FocusNode();
      node.addListener(() {
        if (!node.hasFocus) _commitCell(platform, column);
      });
      return node;
    });
    if (!focusNode.hasFocus) {
      final formatted = formatCurrency(currencySymbol, value);
      if (controller.text != formatted) controller.text = formatted;
    }
    final field = TextField(
      key: Key('calculator-cell-$platform-$column'),
      controller: controller,
      focusNode: focusNode,
      textAlign: TextAlign.right,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(
        isDense: true,
        filled: false,
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(vertical: 4),
      ),
      onSubmitted: (_) => focusNode.unfocus(),
    );
    // In the DataTable, each column is a fixed 92px so values line up; in
    // the compact card layout the field just fills whatever its Expanded
    // slot gives it.
    return compact ? field : SizedBox(width: 92, child: field);
  }

  /// "Inc. postage" isn't directly editable - it's just Item total plus
  /// whatever the postage picker/"cover postage" toggle above says, so
  /// there's nothing sensible to solve for if it were typed into directly.
  Widget _readOnlyCell(
    String platform,
    String column,
    String text, {
    bool compact = false,
  }) {
    final child = Text(
      text,
      key: Key('calculator-cell-$platform-$column'),
      textAlign: TextAlign.right,
    );
    return compact ? child : SizedBox(width: 92, child: child);
  }

  /// Below [Breakpoints.stackedTable], the DataTable's 4 columns don't fit a
  /// phone screen without horizontal scrolling - this collapses each
  /// platform's row into its own card instead, so the page scrolls the way
  /// mobile users expect: down, not sideways. Each row pads itself so the
  /// dividers between them (see [dividedList]) reach the card's full width.
  Widget _compactResultsList(
    List<_PlatformResultRow> rows,
    String currencySymbol,
  ) {
    return Column(
      children: dividedList([
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.platform, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LabeledValue(
                        label: 'You net',
                        child: _editableCell(
                          r.platform,
                          'net',
                          r.finalNet,
                          compact: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LabeledValue(
                        label: 'Item total',
                        child: _editableCell(
                          r.platform,
                          'itemTotal',
                          r.itemTotal,
                          compact: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LabeledValue(
                        label: 'Inc. postage',
                        child: _readOnlyCell(
                          r.platform,
                          'incPostage',
                          formatCurrency(currencySymbol, r.buyerTotal),
                          compact: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < Breakpoints.stackedTable;
    final settings = ref.watch(settingsRepositoryProvider).value;
    final currencySymbol = settings?.currencySymbol ?? '£';
    final shippingRates = settings?.shippingRates ?? const {};
    final platformFees = settings?.platformFees ?? const {};
    final groups = _quickPostageGroups(shippingRates);

    final feeRelevant = platformFees.values.any(
      (pf) =>
          ((pf['percent'] as num?) ?? 0) > 0 ||
          ((pf['fixed'] as num?) ?? 0) > 0,
    );
    if (_postagePrice <= 0 && _coverPostage) _coverPostage = false;

    final flatTiers = [
      for (final g in groups)
        for (final entry in g.tiers.entries)
          if (entry.value != null)
            MapEntry('${g.carrier} ${entry.key}', entry.value!.price),
    ];

    final rows = platformFees.entries.map((entry) {
      final platform = entry.key;
      final pf = entry.value;
      final percent = ((pf['percent'] as num?) ?? 0) / 100;
      final fixed = (pf['fixed'] as num?)?.toDouble() ?? 0;
      final override = _rowOverride[platform];
      final buyerItemPrice =
          override ??
          (_coverFee
              ? _price
              : (_price + fixed) / (1 - percent).clamp(0.01, double.infinity));
      final net = buyerItemPrice * (1 - percent) - fixed;
      final protection = _buyerProtectionFee(platform, buyerItemPrice);
      final itemTotal = buyerItemPrice + protection;
      final buyerTotal = _coverPostage ? itemTotal : itemTotal + _postagePrice;
      final finalNet = _coverPostage ? net - _postagePrice : net;
      final examples = _coverPostage
          ? const <String>[]
          : [
              for (final t in flatTiers)
                if (t.value != _postagePrice)
                  '${t.key} ${formatCurrency(currencySymbol, itemTotal + t.value)}',
            ];
      return _PlatformResultRow(
        platform: platform,
        note: pf['note'] as String?,
        buyerItemPrice: buyerItemPrice,
        protection: protection,
        itemTotal: itemTotal,
        buyerTotal: buyerTotal,
        finalNet: finalNet,
        examples: examples,
      );
    }).toList();
    final hasNotes =
        rows.any(
          (r) => r.protection > 0 || r.note != null || r.examples.isNotEmpty,
        ) ||
        (_coverPostage && _postagePrice > 0);

    return AppScaffold(
      body: BoundedContent(
        width: ContentWidth.narrow,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                    child: Text(
                      'Calculator',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextField(
                                key: const Key('calculator-price-field'),
                                controller: _priceController,
                                decoration: const InputDecoration(
                                  labelText: 'Price you want to keep',
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                onChanged: (_) =>
                                    setState(() => _rowOverride.clear()),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: _postageDropdown(groups)),
                          ],
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            key: const Key(
                              'calculator-postage-toggle-advanced',
                            ),
                            onPressed: () => setState(
                              () => _advancedPostage = !_advancedPostage,
                            ),
                            child: Text(
                              _advancedPostage
                                  ? 'Quick sizes'
                                  : 'More options…',
                            ),
                          ),
                        ),
                        if (feeRelevant) ...[
                          const SizedBox(height: 8),
                          SegmentedButton<bool>(
                            key: const Key('calculator-mode-toggle'),
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(
                                value: false,
                                label: Text('I net this'),
                              ),
                              ButtonSegment(
                                value: true,
                                label: Text('Buyer pays this'),
                              ),
                            ],
                            selected: {_coverFee},
                            onSelectionChanged: (selection) => setState(() {
                              _coverFee = selection.first;
                              _rowOverride.clear();
                            }),
                          ),
                        ],
                        if (_postagePrice > 0)
                          CheckboxListTile(
                            key: const Key(
                              'calculator-cover-postage-checkbox',
                            ),
                            contentPadding: EdgeInsets.zero,
                            value: _coverPostage,
                            title: const Text(
                              "I'll cover postage (bundled into the price, not charged separately)",
                            ),
                            onChanged: (v) =>
                                setState(() => _coverPostage = v ?? false),
                          ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  rows.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.fromLTRB(14, 0, 14, 14),
                          child: Text(
                            'No platform fees configured in Settings yet.',
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Flush (no side padding) in compact mode - see
                            // dividedList/PanelCard's doc comments for why a
                            // divider that stops short of the card's edge
                            // reads as a different, inconsistent style from
                            // one that runs flush to the border.
                            compact
                                ? _compactResultsList(rows, currencySymbol)
                                : Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    child: LayoutBuilder(
                                      builder: (context, constraints) =>
                                          SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: ConstrainedBox(
                                              constraints: BoxConstraints(
                                                minWidth: constraints.maxWidth,
                                              ),
                                              child: DataTable(
                                                headingRowHeight: 36,
                                                dataRowMinHeight: 40,
                                                dataRowMaxHeight: 40,
                                                columns: const [
                                                  DataColumn(
                                                    label: Text('Platform'),
                                                  ),
                                                  DataColumn(
                                                    label: Text('You net'),
                                                    numeric: true,
                                                  ),
                                                  DataColumn(
                                                    label: Text('Item total'),
                                                    numeric: true,
                                                  ),
                                                  DataColumn(
                                                    label: Text(
                                                      'Inc. postage',
                                                    ),
                                                    numeric: true,
                                                  ),
                                                ],
                                                rows: [
                                                  for (final r in rows)
                                                    DataRow(
                                                      cells: [
                                                        DataCell(
                                                          Text(r.platform),
                                                        ),
                                                        DataCell(
                                                          _editableCell(
                                                            r.platform,
                                                            'net',
                                                            r.finalNet,
                                                          ),
                                                        ),
                                                        DataCell(
                                                          _editableCell(
                                                            r.platform,
                                                            'itemTotal',
                                                            r.itemTotal,
                                                          ),
                                                        ),
                                                        DataCell(
                                                          _readOnlyCell(
                                                            r.platform,
                                                            'incPostage',
                                                            formatCurrency(
                                                              currencySymbol,
                                                              r.buyerTotal,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                    ),
                                  ),
                            if (hasNotes)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  0,
                                  14,
                                  14,
                                ),
                                child: ExpansionTile(
                                  key: const Key(
                                    'calculator-results-more-info',
                                  ),
                                  tilePadding: EdgeInsets.zero,
                                  childrenPadding: const EdgeInsets.only(
                                    bottom: 4,
                                  ),
                                  title: Text(
                                    'More info',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                  children: [
                                    for (final r in rows)
                                      if (r.protection > 0 ||
                                          r.note != null ||
                                          r.examples.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: Text(
                                            [
                                              if (r.protection > 0)
                                                'Includes a ${formatCurrency(currencySymbol, r.protection)} Buyer Protection Fee, baked into ${r.platform}\'s price shown - not billed separately at checkout',
                                              if (r.note != null) r.note!,
                                              if (r.examples.isNotEmpty)
                                                '${r.platform}: buyer could instead pick ${r.examples.join(' · ')}',
                                            ].join(' - '),
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        ),
                                    if (_coverPostage && _postagePrice > 0)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: Text(
                                          'Postage (${formatCurrency(currencySymbol, _postagePrice)}) comes out of your cut above, instead of being charged to the buyer.',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ),
                                  ],
                                ),
                              )
                            else
                              SizedBox(height: compact ? 4 : 14),
                          ],
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _postageDropdown(List<_PostageGroup> groups) {
    final shippingRates =
        ref.watch(settingsRepositoryProvider).value?.shippingRates ?? const {};

    // Keyed by a unique string (not price) - two different rates can share
    // the same price (e.g. two carriers' Small parcel both £3.50), which
    // would otherwise violate DropdownButton's "exactly one item per value"
    // requirement if price itself were the dropdown's value.
    final priceByKey = <String, double>{'none': 0};
    final items = <DropdownMenuItem<String>>[
      const DropdownMenuItem(value: 'none', child: Text('None')),
    ];
    if (!_advancedPostage) {
      for (final g in groups) {
        for (final entry in g.tiers.entries) {
          final tier = entry.value;
          if (tier == null) continue;
          final key = 'quick:${g.carrier}:${entry.key}';
          priceByKey[key] = tier.price;
          items.add(
            DropdownMenuItem(
              value: key,
              child: Text(
                '${g.carrier} ${entry.key} - ${tier.price.toStringAsFixed(2)}',
              ),
            ),
          );
        }
      }
    } else {
      for (final entry in shippingRates.entries) {
        for (final size in entry.value.entries) {
          final key = 'adv:${entry.key}:${size.key}';
          priceByKey[key] = size.value;
          items.add(
            DropdownMenuItem(
              value: key,
              child: Text(
                '${entry.key}: ${size.key} (${size.value.toStringAsFixed(2)})',
              ),
            ),
          );
        }
      }
    }
    final selectedKey = priceByKey.entries
        .firstWhere(
          (e) => e.value == _postagePrice,
          orElse: () => const MapEntry('none', 0),
        )
        .key;

    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Postage',
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: const Key('calculator-postage-dropdown'),
          isExpanded: true,
          isDense: true,
          value: selectedKey,
          items: items,
          onChanged: (key) =>
              setState(() => _postagePrice = priceByKey[key] ?? 0),
        ),
      ),
    );
  }
}
