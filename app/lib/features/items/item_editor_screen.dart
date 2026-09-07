import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/formatting.dart';
import '../../app/widgets/responsive.dart';
import '../../data/local/mappers/item_mappers.dart';
import '../../data/remote/api_exception.dart';
import '../../data/repositories/databases_repository.dart';
import '../../data/repositories/items_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/item.dart';
import '../../domain/pipeline.dart';
import '../../data/remote/selected_database.dart';

class ItemEditorScreen extends ConsumerStatefulWidget {
  const ItemEditorScreen({super.key, required this.localId});

  final int? localId;

  @override
  ConsumerState<ItemEditorScreen> createState() => _ItemEditorScreenState();
}

class _PlatformEntry {
  bool selected = false;
  final TextEditingController urlController = TextEditingController();
  DateTime? date;
}

class _ItemEditorScreenState extends ConsumerState<ItemEditorScreen> {
  final _nameController = TextEditingController();
  final _costPriceController = TextEditingController(text: '0');
  final _salePriceController = TextEditingController(text: '0');
  final _feesController = TextEditingController(text: '0');
  final _shippingCostController = TextEditingController(text: '0');
  final _buyerNameController = TextEditingController();
  final _trackingRefController = TextEditingController();
  final _shippingMethodController = TextEditingController();
  final _returnTrackingRefController = TextEditingController();
  final _returnShippingMethodController = TextEditingController();
  final _returnShippingCostController = TextEditingController(text: '0');
  final _sourceController = TextEditingController();
  final _listingTitleController = TextEditingController();
  final _listingDescriptionController = TextEditingController();
  final _notesController = TextEditingController();
  final _reimbursedAmountController = TextEditingController(text: '0');
  final _refundAmountController = TextEditingController(text: '0');
  final _logNoteController = TextEditingController();

  Item? _existing;
  bool _loading = true;

  String _primaryStatus = 'List';
  String _subStatus = 'Draft';
  String? _soldOn;
  DateTime? _statusDate;
  TimeOfDay? _statusTime;
  DateTime? _paidDate;
  bool _packed = false;
  bool _hasPhotos = false;
  bool _archived = false;
  bool _reimbursed = false;
  final Map<String, _PlatformEntry> _platforms = {};

  List<Map<String, dynamic>>? _priceHistory;
  List<Map<String, dynamic>>? _saleHistory;
  List<Map<String, dynamic>>? _activityLog;
  bool _saleHistoryExpanded = false;
  bool _activityLogExpanded = false;
  int _relistedCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // itemsRepositoryProvider builds by watching databasesRepositoryProvider
    // (an AsyncNotifier) and reading its *current* `.value` synchronously -
    // if that's read before the notifier's initial fetch resolves, `.value`
    // is null and the ItemsRepository gets baked in with databaseName: ''
    // permanently (Provider caches the instance; a later resolve rebuilds
    // the provider, but this method's local `repo`/`activeDatabase`
    // variables would still hold the stale one). Awaiting `.future` first
    // guarantees the fetch has completed before itemsRepositoryProvider is
    // ever read, so its databaseName reflects the real active database.
    await ref.read(databasesRepositoryProvider.future);

    Iterable<String> configuredPlatforms = const [];
    try {
      configuredPlatforms = (await ref.read(
        settingsRepositoryProvider.future,
      )).platformFees.keys;
    } catch (_) {
      // Falls back to platformChoices()'s own default set below.
    }
    for (final platform in platformChoices(configuredPlatforms)) {
      _platforms[platform] = _PlatformEntry();
    }

    if (widget.localId != null) {
      final repo = ref.read(itemsRepositoryProvider);
      // A one-shot DAO read, not repo.watchItems().first: subscribing to
      // the live watch() stream just to take its first value and drop the
      // subscription starves widget-test pumpAndSettle() of a settle point
      // while the loading spinner's AnimationController keeps scheduling
      // frames - getByLocalId resolves as a plain Future, same DB/data.
      final row = await repo.db.itemsLocalDao.getByLocalId(widget.localId!);
      _existing = itemFromLocalRow(row!);
      final d = _existing!;
      _nameController.text = d.name;
      _costPriceController.text = d.costPrice.toString();
      _salePriceController.text = d.salePrice.toString();
      _feesController.text = d.fees.toString();
      _shippingCostController.text = d.shippingCost.toString();
      _buyerNameController.text = d.buyerName;
      _trackingRefController.text = d.trackingRef;
      _shippingMethodController.text = d.shippingMethod;
      _returnTrackingRefController.text = d.returnTrackingRef;
      _returnShippingMethodController.text = d.returnShippingMethod;
      _returnShippingCostController.text = d.returnShippingCost.toString();
      _sourceController.text = d.source;
      _listingTitleController.text = d.listingTitle;
      _listingDescriptionController.text = d.listingDescription;
      _notesController.text = d.notes;
      _reimbursedAmountController.text = d.reimbursedAmount.toString();
      _refundAmountController.text = d.refundAmount.toString();
      _primaryStatus = d.primaryStatus;
      _subStatus = d.subStatus;
      _soldOn = d.soldOn.isEmpty ? null : d.soldOn;
      _packed = d.packed;
      _hasPhotos = d.hasPhotos;
      _archived = d.archived;
      _reimbursed = d.reimbursed;
      _relistedCount = d.relistedCount;
      if (d.statusDate.isNotEmpty) {
        if (d.statusDate.length > 10) {
          _statusDate = DateTime.tryParse(d.statusDate.substring(0, 10));
          final timeParts = d.statusDate.substring(11).split(':');
          if (timeParts.length >= 2) {
            _statusTime = TimeOfDay(
              hour: int.tryParse(timeParts[0]) ?? 0,
              minute: int.tryParse(timeParts[1]) ?? 0,
            );
          }
        } else {
          _statusDate = DateTime.tryParse(d.statusDate);
        }
      }
      if (d.paidDate.isNotEmpty) _paidDate = DateTime.tryParse(d.paidDate);
      for (final entry in d.listedOn) {
        final platform = entry['platform'] as String?;
        if (platform == null || !_platforms.containsKey(platform)) continue;
        final p = _platforms[platform]!;
        p.selected = true;
        p.urlController.text = entry['url'] as String? ?? '';
        final date = entry['date'] as String?;
        if (date != null && date.isNotEmpty) p.date = DateTime.tryParse(date);
      }
      unawaited(_loadPriceHistory());
      unawaited(_loadSaleHistory());
      unawaited(_loadActivityLog());
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadPriceHistory() async {
    try {
      final rows = await ref
          .read(itemsRepositoryProvider)
          .getPrices(widget.localId!);
      if (mounted) setState(() => _priceHistory = rows);
    } catch (_) {
      if (mounted) setState(() => _priceHistory = []);
    }
  }

  Future<void> _loadSaleHistory() async {
    try {
      final rows = await ref
          .read(itemsRepositoryProvider)
          .getSales(widget.localId!);
      if (mounted) setState(() => _saleHistory = rows);
    } catch (_) {
      if (mounted) setState(() => _saleHistory = []);
    }
  }

  Future<void> _loadActivityLog() async {
    try {
      final rows = await ref
          .read(itemsRepositoryProvider)
          .getLog(widget.localId!);
      if (mounted) setState(() => _activityLog = rows);
    } catch (_) {
      if (mounted) setState(() => _activityLog = []);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costPriceController.dispose();
    _salePriceController.dispose();
    _feesController.dispose();
    _shippingCostController.dispose();
    _buyerNameController.dispose();
    _trackingRefController.dispose();
    _shippingMethodController.dispose();
    _returnTrackingRefController.dispose();
    _returnShippingMethodController.dispose();
    _returnShippingCostController.dispose();
    _sourceController.dispose();
    _listingTitleController.dispose();
    _listingDescriptionController.dispose();
    _notesController.dispose();
    _reimbursedAmountController.dispose();
    _refundAmountController.dispose();
    _logNoteController.dispose();
    for (final p in _platforms.values) {
      p.urlController.dispose();
    }
    super.dispose();
  }

  bool get _isReturnWaiting =>
      _primaryStatus == 'Return' &&
      ['Label sent', 'In transit'].contains(_subStatus);
  bool get _showDateField =>
      _subStatus == 'Pending payment' || _isReturnWaiting;
  bool get _showReimburse =>
      ['Item lost', 'Item damaged'].contains(_subStatus) ||
      (_primaryStatus == 'Return' && _subStatus == 'Lost in transit');
  bool get _showRefundAmount => _subStatus == 'Partial refund';
  bool get _canPackOrPhoto => isPreShip(_primaryStatus, _subStatus);

  String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  double _num(TextEditingController c) => double.tryParse(c.text) ?? 0;

  Future<void> _save() async {
    final repo = ref.read(itemsRepositoryProvider);
    final activeDatabase =
        ref.read(effectiveDatabaseProvider);

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Item name is required')));
      return;
    }

    final listedOn = [
      for (final entry in _platforms.entries)
        if (entry.value.selected)
          {
            'platform': entry.key,
            'url': entry.value.urlController.text,
            'date': entry.value.date != null ? _iso(entry.value.date!) : '',
          },
    ];

    String statusDateValue = '';
    if (_showDateField && _statusDate != null) {
      statusDateValue = _statusTime != null
          ? '${_iso(_statusDate!)} ${_statusTime!.hour.toString().padLeft(2, '0')}:${_statusTime!.minute.toString().padLeft(2, '0')}:00'
          : _iso(_statusDate!);
    }
    final paidDateValue = _subStatus == 'Paid' && _paidDate != null
        ? _iso(_paidDate!)
        : '';

    final now = DateTime.now().toIso8601String();
    final draft = Item(
      localId: _existing?.localId ?? 0,
      serverId: _existing?.serverId,
      databaseName: activeDatabase,
      version: _existing?.version ?? 1,
      syncStatus: _existing?.syncStatus ?? 'pending',
      name: _nameController.text.trim(),
      primaryStatus: _primaryStatus,
      subStatus: _subStatus,
      listedOn: listedOn,
      soldOn: _soldOn ?? '',
      buyerName: _buyerNameController.text,
      costPrice: _num(_costPriceController),
      salePrice: _num(_salePriceController),
      fees: _num(_feesController),
      shippingCost: _num(_shippingCostController),
      shippingMethod: _shippingMethodController.text,
      packed: _packed,
      hasPhotos: _hasPhotos,
      trackingRef: _trackingRefController.text,
      returnTrackingRef: _returnTrackingRefController.text,
      returnShippingMethod: _returnShippingMethodController.text,
      returnShippingCost: _num(_returnShippingCostController),
      source: _sourceController.text,
      statusDate: statusDateValue,
      paidDate: paidDateValue,
      pendingPaymentDate: _existing?.pendingPaymentDate ?? '',
      reducedAt: _existing?.reducedAt ?? '',
      reimbursed: _reimbursed,
      reimbursedAmount: _num(_reimbursedAmountController),
      refundAmount: _num(_refundAmountController),
      listingTitle: _listingTitleController.text,
      listingDescription: _listingDescriptionController.text,
      archived: _archived,
      notes: _notesController.text,
      relistedCount: _relistedCount,
      deletedAt: _existing?.deletedAt ?? '',
      createdAt: _existing?.createdAt ?? now,
      updatedAt: now,
    );

    if (_existing == null) {
      await repo.createItem(draft);
    } else {
      await repo.updateItem(draft, changedFields: itemToServerFields(draft));
    }
    // Navigator.maybePop() (plain Flutter, not go_router-specific) pops the
    // current route if there's something to pop and safely no-ops otherwise
    // - unlike context.pop() (go_router's GoRouterHelper.pop), which throws
    // GoError: There is nothing to pop when the page stack has only one
    // entry. The real app always reaches this screen via context.push(...)
    // (see ItemsListScreen), so there IS a page under it to pop back to -
    // go_router's routing is built on top of a real Navigator, so popping it
    // is the standard, supported way to go back to whichever screen pushed
    // this one. This also works unchanged in this screen's widget tests,
    // which host it in a bare MaterialApp (no GoRouter) - MaterialApp always
    // has an implicit Navigator, so maybePop() finds it there too.
    if (mounted) Navigator.of(context).maybePop();
  }

  Future<void> _delete() async {
    if (_existing == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('This permanently deletes "${_existing!.name}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('item-editor-delete-confirm-button'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(itemsRepositoryProvider).deleteItem(_existing!.localId);
    if (mounted) Navigator.of(context).maybePop();
  }

  Future<void> _copyToClipboard(
    String text, {
    required String emptyMessage,
  }) async {
    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(emptyMessage)));
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Copied to clipboard.')));
  }

  Future<void> _pickStatusDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _statusDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _statusDate = picked);
  }

  Future<void> _pickStatusTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _statusTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _statusTime = picked);
  }

  Future<void> _pickPaidDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paidDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _paidDate = picked);
  }

  Future<void> _pickPlatformDate(_PlatformEntry entry) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: entry.date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => entry.date = picked);
  }

  Future<void> _resetRelistedCount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset the Relisted count to 0?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref
          .read(itemsRepositoryProvider)
          .resetRelistedCount(widget.localId!);
      if (mounted) setState(() => _relistedCount = 0);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _addLogNote() async {
    final note = _logNoteController.text.trim();
    if (note.isEmpty) return;
    try {
      await ref.read(itemsRepositoryProvider).postLog(widget.localId!, note);
      _logNoteController.clear();
      await _loadActivityLog();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _editSaleReturnCost(Map<String, dynamic> sale) async {
    final controller = TextEditingController(
      text: '${sale['return_shipping_cost'] ?? 0}',
    );
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Return shipping cost'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Amount'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).pop(double.tryParse(controller.text) ?? 0),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == null) return;
    try {
      await ref
          .read(itemsRepositoryProvider)
          .updateSaleReturnShippingCost(
            widget.localId!,
            sale['id'] as int,
            result,
          );
      await _loadSaleHistory();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final currencySymbol =
        ref.watch(settingsRepositoryProvider).value?.currencySymbol ?? '£';

    return Scaffold(
      appBar: AppBar(title: Text(_existing == null ? 'New item' : 'Edit item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: BoundedContent(
          width: ContentWidth.narrow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _section('DETAILS', [
                TextField(
                  key: const Key('item-editor-name-field'),
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Item name'),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _dropdown<String>(
                        key: const Key('item-editor-status-dropdown'),
                        label: 'Status',
                        value: _primaryStatus,
                        items: primaryStatuses,
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() {
                            _primaryStatus = v;
                            _subStatus = subStatuses[v]!.first;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _dropdown<String>(
                        key: const Key('item-editor-substatus-dropdown'),
                        label: 'Sub-status',
                        value: _subStatus,
                        items: subStatuses[_primaryStatus]!,
                        onChanged: (v) =>
                            setState(() => _subStatus = v ?? _subStatus),
                      ),
                    ),
                  ],
                ),
                if (_showDateField)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          key: const Key('item-editor-status-date-button'),
                          onPressed: _pickStatusDate,
                          child: Text(
                            _statusDate == null
                                ? (_isReturnWaiting
                                      ? 'Return due date'
                                      : 'Due date')
                                : formatDate(_iso(_statusDate!)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _pickStatusTime,
                          child: Text(
                            _statusTime == null
                                ? 'Time (optional)'
                                : _statusTime!.format(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (_subStatus == 'Paid')
                  OutlinedButton(
                    key: const Key('item-editor-paid-date-button'),
                    onPressed: _pickPaidDate,
                    child: Text(
                      _paidDate == null
                          ? 'Payment date'
                          : formatDate(_iso(_paidDate!)),
                    ),
                  ),
              ]),
              const SizedBox(height: 16),
              _section('PRICING', [
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        'item-editor-cost-price-field',
                        'Cost price',
                        _costPriceController,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        'item-editor-sale-price-field',
                        'Sale price',
                        _salePriceController,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        'item-editor-fees-field',
                        'Fees',
                        _feesController,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        'item-editor-shipping-cost-field',
                        'Shipping cost',
                        _shippingCostController,
                      ),
                    ),
                  ],
                ),
              ]),
              const SizedBox(height: 16),
              _section('LISTED ON', [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in _platforms.entries)
                      FilterChip(
                        key: Key('item-editor-platform-${entry.key}'),
                        label: Text(entry.key),
                        selected: entry.value.selected,
                        onSelected: (v) =>
                            setState(() => entry.value.selected = v),
                      ),
                  ],
                ),
                for (final entry in _platforms.entries)
                  if (entry.value.selected)
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            key: Key('item-editor-platform-url-${entry.key}'),
                            controller: entry.value.urlController,
                            decoration: InputDecoration(
                              labelText: '${entry.key} listing URL',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _pickPlatformDate(entry.value),
                            child: Text(
                              entry.value.date == null
                                  ? 'Listed date'
                                  : formatDate(_iso(entry.value.date!)),
                            ),
                          ),
                        ),
                      ],
                    ),
                _dropdown<String>(
                  key: const Key('item-editor-sold-on-dropdown'),
                  label: 'Sold on',
                  value: _soldOn,
                  items: _platforms.keys.toList(),
                  nullLabel: '-',
                  onChanged: (v) => setState(() => _soldOn = v),
                ),
              ]),
              const SizedBox(height: 16),
              _section('SALE & SHIPPING', [
                TextField(
                  key: const Key('item-editor-buyer-field'),
                  controller: _buyerNameController,
                  decoration: const InputDecoration(
                    labelText: 'Buyer username',
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('item-editor-tracking-field'),
                        controller: _trackingRefController,
                        decoration: const InputDecoration(
                          labelText: 'Tracking reference',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        key: const Key('item-editor-shipping-method-field'),
                        controller: _shippingMethodController,
                        decoration: const InputDecoration(
                          labelText: 'Shipping method',
                        ),
                      ),
                    ),
                  ],
                ),
                if (_primaryStatus == 'Return')
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('item-editor-return-tracking-field'),
                          controller: _returnTrackingRefController,
                          decoration: const InputDecoration(
                            labelText: 'Return tracking reference',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _returnShippingMethodController,
                          decoration: const InputDecoration(
                            labelText: 'Return shipping method',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _numberField(
                          null,
                          'Return label cost',
                          _returnShippingCostController,
                        ),
                      ),
                    ],
                  ),
              ]),
              const SizedBox(height: 16),
              _section('LISTING CONTENT', [
                TextField(
                  key: const Key('item-editor-source-field'),
                  controller: _sourceController,
                  decoration: const InputDecoration(
                    labelText: 'Source (where bought/from)',
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('item-editor-listing-title-field'),
                        controller: _listingTitleController,
                        decoration: const InputDecoration(
                          labelText: 'Header/Title of listing',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _copyToClipboard(
                        _listingTitleController.text,
                        emptyMessage: 'Nothing to copy yet',
                      ),
                      child: const Text('Copy'),
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('item-editor-listing-description-field'),
                        controller: _listingDescriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                        maxLines: 4,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _copyToClipboard(
                        _listingDescriptionController.text,
                        emptyMessage: 'Nothing to copy yet',
                      ),
                      child: const Text('Copy'),
                    ),
                  ],
                ),
              ]),
              const SizedBox(height: 16),
              _section('STATUS & ADJUSTMENTS', [
                Wrap(
                  spacing: 16,
                  children: [
                    if (_canPackOrPhoto) ...[
                      FilterChip(
                        key: const Key('item-editor-packed-checkbox'),
                        label: const Text('Packed'),
                        selected: _packed,
                        onSelected: (v) => setState(() => _packed = v),
                      ),
                      FilterChip(
                        key: const Key('item-editor-photos-checkbox'),
                        label: const Text('Has photos'),
                        selected: _hasPhotos,
                        onSelected: (v) => setState(() => _hasPhotos = v),
                      ),
                    ],
                    FilterChip(
                      key: const Key('item-editor-archived-checkbox'),
                      label: const Text('Archived'),
                      selected: _archived,
                      onSelected: (v) => setState(() => _archived = v),
                    ),
                  ],
                ),
                if (_showReimburse)
                  Row(
                    children: [
                      FilterChip(
                        label: const Text('Reimbursed by platform'),
                        selected: _reimbursed,
                        onSelected: (v) => setState(() => _reimbursed = v),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 140,
                        child: _numberField(
                          null,
                          'Amount',
                          _reimbursedAmountController,
                        ),
                      ),
                    ],
                  ),
                if (_showRefundAmount)
                  SizedBox(
                    width: 160,
                    child: _numberField(
                      null,
                      'Refund amount (to buyer)',
                      _refundAmountController,
                    ),
                  ),
              ]),
              const SizedBox(height: 16),
              _section('NOTES', [
                TextField(
                  key: const Key('item-editor-notes-field'),
                  controller: _notesController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                  maxLines: 3,
                ),
              ]),
              if (_existing != null) ...[
                const SizedBox(height: 16),
                _section('HISTORY', [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Price history',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _priceHistoryText(currencySymbol),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => setState(
                      () => _saleHistoryExpanded = !_saleHistoryExpanded,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Past sales',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Icon(
                          _saleHistoryExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                  if (_saleHistoryExpanded) _saleHistorySection(currencySymbol),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => setState(
                          () => _activityLogExpanded = !_activityLogExpanded,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Activity log',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Icon(
                              _activityLogExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Relisted: $_relistedCount',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      IconButton(
                        key: const Key('item-editor-reset-relisted-button'),
                        icon: const Icon(Icons.refresh, size: 18),
                        tooltip: 'Reset count to 0',
                        onPressed: _resetRelistedCount,
                      ),
                    ],
                  ),
                  if (_activityLogExpanded) _activityLogSection(),
                ]),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      key: const Key('item-editor-save-button'),
                      onPressed: _save,
                      child: const Text('Save'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  if (_existing != null) ...[
                    const SizedBox(width: 12),
                    TextButton(
                      key: const Key('item-editor-delete-button'),
                      onPressed: _delete,
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: const Text('Delete'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Groups related fields into a titled [Card] instead of the old flat list
  /// of same-looking boxes with no visual hierarchy - callers pass the
  /// section's fields untouched by spacing/conditionals; this inserts the
  /// 12px gaps and drops empty slots so `if`/`for` entries that evaluate to
  /// nothing don't leave a stray gap.
  Widget _section(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              children[i],
            ],
          ],
        ),
      ),
    );
  }

  Widget _numberField(
    String? key,
    String label,
    TextEditingController controller,
  ) {
    return TextField(
      key: key == null ? null : Key(key),
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
    );
  }

  /// A fully-controlled dropdown (plain [DropdownButton], not
  /// [DropdownButtonFormField]) - the FormField variant only reads its
  /// `initialValue` on first build and ignores later changes, which breaks
  /// exactly the cases this screen needs most (Status resetting Sub-status
  /// to a new value programmatically). [itemLabel] defaults to
  /// [Object.toString], [nullLabel] adds a leading `null`-valued entry
  /// (e.g. "-" for Sold on, "Select a template..." for the template picker).
  Widget _dropdown<T>({
    Key? key,
    required String label,
    required T? value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    String Function(T)? itemLabel,
    String? nullLabel,
  }) {
    final labelOf = itemLabel ?? (T item) => item.toString();
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          key: key,
          isExpanded: true,
          isDense: true,
          value: value,
          items: [
            if (nullLabel != null) DropdownMenuItem<T>(child: Text(nullLabel)),
            for (final item in items)
              DropdownMenuItem<T>(value: item, child: Text(labelOf(item))),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  String _priceHistoryText(String currencySymbol) {
    final rows = _priceHistory;
    if (rows == null) return 'Loading...';
    if (rows.isEmpty) return 'No price changes recorded yet.';
    return rows.reversed
        .map(
          (r) =>
              '${formatCurrency(currencySymbol, (r['price'] as num?)?.toDouble())} (${formatDate((r['recorded_at'] as String?)?.substring(0, 10))})',
        )
        .join(' > ');
  }

  Widget _saleHistorySection(String currencySymbol) {
    final rows = _saleHistory;
    if (rows == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text('Loading...'),
      );
    }
    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text('No past sales recorded yet.'),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final sale in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${sale['sold_on'] ?? 'Unknown platform'}${sale['buyer_name'] != null && (sale['buyer_name'] as String).isNotEmpty ? ' - ${sale['buyer_name']}' : ''} - ${formatCurrency(currencySymbol, (sale['sale_price'] as num?)?.toDouble())}',
                  ),
                  Text(
                    '${sale['ended_status'] ?? ''} · ended ${formatDate((sale['ended_at'] as String?)?.substring(0, 10))}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Row(
                    children: [
                      Text(
                        'Return shipping: ${formatCurrency(currencySymbol, (sale['return_shipping_cost'] as num?)?.toDouble())}',
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        onPressed: () => _editSaleReturnCost(sale),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _activityLogSection() {
    final rows = _activityLog;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (rows == null)
            const Text('Loading...')
          else if (rows.isEmpty)
            const Text('No activity yet.')
          else
            for (final entry in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${formatDate((entry['created_at'] as String?)?.substring(0, 10))} - ${entry['note']}',
                ),
              ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('item-editor-log-note-field'),
                  controller: _logNoteController,
                  decoration: const InputDecoration(hintText: 'Add a note...'),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                key: const Key('item-editor-log-add-button'),
                onPressed: _addLogNote,
                child: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
