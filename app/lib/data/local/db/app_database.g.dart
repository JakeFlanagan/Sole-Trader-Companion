// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalItemsTable extends LocalItems
    with TableInfo<$LocalItemsTable, LocalItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _databaseNameMeta = const VerificationMeta(
    'databaseName',
  );
  @override
  late final GeneratedColumn<String> databaseName = GeneratedColumn<String>(
    'database_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryStatusMeta = const VerificationMeta(
    'primaryStatus',
  );
  @override
  late final GeneratedColumn<String> primaryStatus = GeneratedColumn<String>(
    'primary_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('List'),
  );
  static const VerificationMeta _subStatusMeta = const VerificationMeta(
    'subStatus',
  );
  @override
  late final GeneratedColumn<String> subStatus = GeneratedColumn<String>(
    'sub_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Draft'),
  );
  static const VerificationMeta _listedOnMeta = const VerificationMeta(
    'listedOn',
  );
  @override
  late final GeneratedColumn<String> listedOn = GeneratedColumn<String>(
    'listed_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _soldOnMeta = const VerificationMeta('soldOn');
  @override
  late final GeneratedColumn<String> soldOn = GeneratedColumn<String>(
    'sold_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _buyerNameMeta = const VerificationMeta(
    'buyerName',
  );
  @override
  late final GeneratedColumn<String> buyerName = GeneratedColumn<String>(
    'buyer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _costPriceMeta = const VerificationMeta(
    'costPrice',
  );
  @override
  late final GeneratedColumn<double> costPrice = GeneratedColumn<double>(
    'cost_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _salePriceMeta = const VerificationMeta(
    'salePrice',
  );
  @override
  late final GeneratedColumn<double> salePrice = GeneratedColumn<double>(
    'sale_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _feesMeta = const VerificationMeta('fees');
  @override
  late final GeneratedColumn<double> fees = GeneratedColumn<double>(
    'fees',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shippingCostMeta = const VerificationMeta(
    'shippingCost',
  );
  @override
  late final GeneratedColumn<double> shippingCost = GeneratedColumn<double>(
    'shipping_cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shippingMethodMeta = const VerificationMeta(
    'shippingMethod',
  );
  @override
  late final GeneratedColumn<String> shippingMethod = GeneratedColumn<String>(
    'shipping_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _packedMeta = const VerificationMeta('packed');
  @override
  late final GeneratedColumn<bool> packed = GeneratedColumn<bool>(
    'packed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("packed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasPhotosMeta = const VerificationMeta(
    'hasPhotos',
  );
  @override
  late final GeneratedColumn<bool> hasPhotos = GeneratedColumn<bool>(
    'has_photos',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_photos" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _trackingRefMeta = const VerificationMeta(
    'trackingRef',
  );
  @override
  late final GeneratedColumn<String> trackingRef = GeneratedColumn<String>(
    'tracking_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _returnTrackingRefMeta = const VerificationMeta(
    'returnTrackingRef',
  );
  @override
  late final GeneratedColumn<String> returnTrackingRef =
      GeneratedColumn<String>(
        'return_tracking_ref',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _returnShippingMethodMeta =
      const VerificationMeta('returnShippingMethod');
  @override
  late final GeneratedColumn<String> returnShippingMethod =
      GeneratedColumn<String>(
        'return_shipping_method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _returnShippingCostMeta =
      const VerificationMeta('returnShippingCost');
  @override
  late final GeneratedColumn<double> returnShippingCost =
      GeneratedColumn<double>(
        'return_shipping_cost',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusDateMeta = const VerificationMeta(
    'statusDate',
  );
  @override
  late final GeneratedColumn<String> statusDate = GeneratedColumn<String>(
    'status_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _paidDateMeta = const VerificationMeta(
    'paidDate',
  );
  @override
  late final GeneratedColumn<String> paidDate = GeneratedColumn<String>(
    'paid_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _pendingPaymentDateMeta =
      const VerificationMeta('pendingPaymentDate');
  @override
  late final GeneratedColumn<String> pendingPaymentDate =
      GeneratedColumn<String>(
        'pending_payment_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _reducedAtMeta = const VerificationMeta(
    'reducedAt',
  );
  @override
  late final GeneratedColumn<String> reducedAt = GeneratedColumn<String>(
    'reduced_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _reimbursedMeta = const VerificationMeta(
    'reimbursed',
  );
  @override
  late final GeneratedColumn<bool> reimbursed = GeneratedColumn<bool>(
    'reimbursed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reimbursed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reimbursedAmountMeta = const VerificationMeta(
    'reimbursedAmount',
  );
  @override
  late final GeneratedColumn<double> reimbursedAmount = GeneratedColumn<double>(
    'reimbursed_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _refundAmountMeta = const VerificationMeta(
    'refundAmount',
  );
  @override
  late final GeneratedColumn<double> refundAmount = GeneratedColumn<double>(
    'refund_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _listingTitleMeta = const VerificationMeta(
    'listingTitle',
  );
  @override
  late final GeneratedColumn<String> listingTitle = GeneratedColumn<String>(
    'listing_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _listingDescriptionMeta =
      const VerificationMeta('listingDescription');
  @override
  late final GeneratedColumn<String> listingDescription =
      GeneratedColumn<String>(
        'listing_description',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _relistedCountMeta = const VerificationMeta(
    'relistedCount',
  );
  @override
  late final GeneratedColumn<int> relistedCount = GeneratedColumn<int>(
    'relisted_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    serverId,
    databaseName,
    version,
    syncStatus,
    name,
    primaryStatus,
    subStatus,
    listedOn,
    soldOn,
    buyerName,
    costPrice,
    salePrice,
    fees,
    shippingCost,
    shippingMethod,
    packed,
    hasPhotos,
    trackingRef,
    returnTrackingRef,
    returnShippingMethod,
    returnShippingCost,
    source,
    statusDate,
    paidDate,
    pendingPaymentDate,
    reducedAt,
    reimbursed,
    reimbursedAmount,
    refundAmount,
    listingTitle,
    listingDescription,
    archived,
    notes,
    relistedCount,
    deletedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('database_name')) {
      context.handle(
        _databaseNameMeta,
        databaseName.isAcceptableOrUnknown(
          data['database_name']!,
          _databaseNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_databaseNameMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('primary_status')) {
      context.handle(
        _primaryStatusMeta,
        primaryStatus.isAcceptableOrUnknown(
          data['primary_status']!,
          _primaryStatusMeta,
        ),
      );
    }
    if (data.containsKey('sub_status')) {
      context.handle(
        _subStatusMeta,
        subStatus.isAcceptableOrUnknown(data['sub_status']!, _subStatusMeta),
      );
    }
    if (data.containsKey('listed_on')) {
      context.handle(
        _listedOnMeta,
        listedOn.isAcceptableOrUnknown(data['listed_on']!, _listedOnMeta),
      );
    }
    if (data.containsKey('sold_on')) {
      context.handle(
        _soldOnMeta,
        soldOn.isAcceptableOrUnknown(data['sold_on']!, _soldOnMeta),
      );
    }
    if (data.containsKey('buyer_name')) {
      context.handle(
        _buyerNameMeta,
        buyerName.isAcceptableOrUnknown(data['buyer_name']!, _buyerNameMeta),
      );
    }
    if (data.containsKey('cost_price')) {
      context.handle(
        _costPriceMeta,
        costPrice.isAcceptableOrUnknown(data['cost_price']!, _costPriceMeta),
      );
    }
    if (data.containsKey('sale_price')) {
      context.handle(
        _salePriceMeta,
        salePrice.isAcceptableOrUnknown(data['sale_price']!, _salePriceMeta),
      );
    }
    if (data.containsKey('fees')) {
      context.handle(
        _feesMeta,
        fees.isAcceptableOrUnknown(data['fees']!, _feesMeta),
      );
    }
    if (data.containsKey('shipping_cost')) {
      context.handle(
        _shippingCostMeta,
        shippingCost.isAcceptableOrUnknown(
          data['shipping_cost']!,
          _shippingCostMeta,
        ),
      );
    }
    if (data.containsKey('shipping_method')) {
      context.handle(
        _shippingMethodMeta,
        shippingMethod.isAcceptableOrUnknown(
          data['shipping_method']!,
          _shippingMethodMeta,
        ),
      );
    }
    if (data.containsKey('packed')) {
      context.handle(
        _packedMeta,
        packed.isAcceptableOrUnknown(data['packed']!, _packedMeta),
      );
    }
    if (data.containsKey('has_photos')) {
      context.handle(
        _hasPhotosMeta,
        hasPhotos.isAcceptableOrUnknown(data['has_photos']!, _hasPhotosMeta),
      );
    }
    if (data.containsKey('tracking_ref')) {
      context.handle(
        _trackingRefMeta,
        trackingRef.isAcceptableOrUnknown(
          data['tracking_ref']!,
          _trackingRefMeta,
        ),
      );
    }
    if (data.containsKey('return_tracking_ref')) {
      context.handle(
        _returnTrackingRefMeta,
        returnTrackingRef.isAcceptableOrUnknown(
          data['return_tracking_ref']!,
          _returnTrackingRefMeta,
        ),
      );
    }
    if (data.containsKey('return_shipping_method')) {
      context.handle(
        _returnShippingMethodMeta,
        returnShippingMethod.isAcceptableOrUnknown(
          data['return_shipping_method']!,
          _returnShippingMethodMeta,
        ),
      );
    }
    if (data.containsKey('return_shipping_cost')) {
      context.handle(
        _returnShippingCostMeta,
        returnShippingCost.isAcceptableOrUnknown(
          data['return_shipping_cost']!,
          _returnShippingCostMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('status_date')) {
      context.handle(
        _statusDateMeta,
        statusDate.isAcceptableOrUnknown(data['status_date']!, _statusDateMeta),
      );
    }
    if (data.containsKey('paid_date')) {
      context.handle(
        _paidDateMeta,
        paidDate.isAcceptableOrUnknown(data['paid_date']!, _paidDateMeta),
      );
    }
    if (data.containsKey('pending_payment_date')) {
      context.handle(
        _pendingPaymentDateMeta,
        pendingPaymentDate.isAcceptableOrUnknown(
          data['pending_payment_date']!,
          _pendingPaymentDateMeta,
        ),
      );
    }
    if (data.containsKey('reduced_at')) {
      context.handle(
        _reducedAtMeta,
        reducedAt.isAcceptableOrUnknown(data['reduced_at']!, _reducedAtMeta),
      );
    }
    if (data.containsKey('reimbursed')) {
      context.handle(
        _reimbursedMeta,
        reimbursed.isAcceptableOrUnknown(data['reimbursed']!, _reimbursedMeta),
      );
    }
    if (data.containsKey('reimbursed_amount')) {
      context.handle(
        _reimbursedAmountMeta,
        reimbursedAmount.isAcceptableOrUnknown(
          data['reimbursed_amount']!,
          _reimbursedAmountMeta,
        ),
      );
    }
    if (data.containsKey('refund_amount')) {
      context.handle(
        _refundAmountMeta,
        refundAmount.isAcceptableOrUnknown(
          data['refund_amount']!,
          _refundAmountMeta,
        ),
      );
    }
    if (data.containsKey('listing_title')) {
      context.handle(
        _listingTitleMeta,
        listingTitle.isAcceptableOrUnknown(
          data['listing_title']!,
          _listingTitleMeta,
        ),
      );
    }
    if (data.containsKey('listing_description')) {
      context.handle(
        _listingDescriptionMeta,
        listingDescription.isAcceptableOrUnknown(
          data['listing_description']!,
          _listingDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('relisted_count')) {
      context.handle(
        _relistedCountMeta,
        relistedCount.isAcceptableOrUnknown(
          data['relisted_count']!,
          _relistedCountMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  LocalItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalItem(
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      databaseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}database_name'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      primaryStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_status'],
      )!,
      subStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sub_status'],
      )!,
      listedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listed_on'],
      )!,
      soldOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sold_on'],
      )!,
      buyerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_name'],
      )!,
      costPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost_price'],
      )!,
      salePrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sale_price'],
      )!,
      fees: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fees'],
      )!,
      shippingCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}shipping_cost'],
      )!,
      shippingMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shipping_method'],
      )!,
      packed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}packed'],
      )!,
      hasPhotos: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_photos'],
      )!,
      trackingRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_ref'],
      )!,
      returnTrackingRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}return_tracking_ref'],
      )!,
      returnShippingMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}return_shipping_method'],
      )!,
      returnShippingCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}return_shipping_cost'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      statusDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_date'],
      )!,
      paidDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_date'],
      )!,
      pendingPaymentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pending_payment_date'],
      )!,
      reducedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reduced_at'],
      )!,
      reimbursed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reimbursed'],
      )!,
      reimbursedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reimbursed_amount'],
      )!,
      refundAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}refund_amount'],
      )!,
      listingTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing_title'],
      )!,
      listingDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing_description'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      relistedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relisted_count'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalItemsTable createAlias(String alias) {
    return $LocalItemsTable(attachedDatabase, alias);
  }
}

class LocalItem extends DataClass implements Insertable<LocalItem> {
  final int localId;
  final int? serverId;
  final String databaseName;
  final int version;
  final String syncStatus;
  final String name;
  final String primaryStatus;
  final String subStatus;
  final String listedOn;
  final String soldOn;
  final String buyerName;
  final double costPrice;
  final double salePrice;
  final double fees;
  final double shippingCost;
  final String shippingMethod;
  final bool packed;
  final bool hasPhotos;
  final String trackingRef;
  final String returnTrackingRef;
  final String returnShippingMethod;
  final double returnShippingCost;
  final String source;
  final String statusDate;
  final String paidDate;
  final String pendingPaymentDate;
  final String reducedAt;
  final bool reimbursed;
  final double reimbursedAmount;
  final double refundAmount;
  final String listingTitle;
  final String listingDescription;
  final bool archived;
  final String notes;
  final int relistedCount;
  final String deletedAt;
  final String createdAt;
  final String updatedAt;
  const LocalItem({
    required this.localId,
    this.serverId,
    required this.databaseName,
    required this.version,
    required this.syncStatus,
    required this.name,
    required this.primaryStatus,
    required this.subStatus,
    required this.listedOn,
    required this.soldOn,
    required this.buyerName,
    required this.costPrice,
    required this.salePrice,
    required this.fees,
    required this.shippingCost,
    required this.shippingMethod,
    required this.packed,
    required this.hasPhotos,
    required this.trackingRef,
    required this.returnTrackingRef,
    required this.returnShippingMethod,
    required this.returnShippingCost,
    required this.source,
    required this.statusDate,
    required this.paidDate,
    required this.pendingPaymentDate,
    required this.reducedAt,
    required this.reimbursed,
    required this.reimbursedAmount,
    required this.refundAmount,
    required this.listingTitle,
    required this.listingDescription,
    required this.archived,
    required this.notes,
    required this.relistedCount,
    required this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_id'] = Variable<int>(localId);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['database_name'] = Variable<String>(databaseName);
    map['version'] = Variable<int>(version);
    map['sync_status'] = Variable<String>(syncStatus);
    map['name'] = Variable<String>(name);
    map['primary_status'] = Variable<String>(primaryStatus);
    map['sub_status'] = Variable<String>(subStatus);
    map['listed_on'] = Variable<String>(listedOn);
    map['sold_on'] = Variable<String>(soldOn);
    map['buyer_name'] = Variable<String>(buyerName);
    map['cost_price'] = Variable<double>(costPrice);
    map['sale_price'] = Variable<double>(salePrice);
    map['fees'] = Variable<double>(fees);
    map['shipping_cost'] = Variable<double>(shippingCost);
    map['shipping_method'] = Variable<String>(shippingMethod);
    map['packed'] = Variable<bool>(packed);
    map['has_photos'] = Variable<bool>(hasPhotos);
    map['tracking_ref'] = Variable<String>(trackingRef);
    map['return_tracking_ref'] = Variable<String>(returnTrackingRef);
    map['return_shipping_method'] = Variable<String>(returnShippingMethod);
    map['return_shipping_cost'] = Variable<double>(returnShippingCost);
    map['source'] = Variable<String>(source);
    map['status_date'] = Variable<String>(statusDate);
    map['paid_date'] = Variable<String>(paidDate);
    map['pending_payment_date'] = Variable<String>(pendingPaymentDate);
    map['reduced_at'] = Variable<String>(reducedAt);
    map['reimbursed'] = Variable<bool>(reimbursed);
    map['reimbursed_amount'] = Variable<double>(reimbursedAmount);
    map['refund_amount'] = Variable<double>(refundAmount);
    map['listing_title'] = Variable<String>(listingTitle);
    map['listing_description'] = Variable<String>(listingDescription);
    map['archived'] = Variable<bool>(archived);
    map['notes'] = Variable<String>(notes);
    map['relisted_count'] = Variable<int>(relistedCount);
    map['deleted_at'] = Variable<String>(deletedAt);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  LocalItemsCompanion toCompanion(bool nullToAbsent) {
    return LocalItemsCompanion(
      localId: Value(localId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      databaseName: Value(databaseName),
      version: Value(version),
      syncStatus: Value(syncStatus),
      name: Value(name),
      primaryStatus: Value(primaryStatus),
      subStatus: Value(subStatus),
      listedOn: Value(listedOn),
      soldOn: Value(soldOn),
      buyerName: Value(buyerName),
      costPrice: Value(costPrice),
      salePrice: Value(salePrice),
      fees: Value(fees),
      shippingCost: Value(shippingCost),
      shippingMethod: Value(shippingMethod),
      packed: Value(packed),
      hasPhotos: Value(hasPhotos),
      trackingRef: Value(trackingRef),
      returnTrackingRef: Value(returnTrackingRef),
      returnShippingMethod: Value(returnShippingMethod),
      returnShippingCost: Value(returnShippingCost),
      source: Value(source),
      statusDate: Value(statusDate),
      paidDate: Value(paidDate),
      pendingPaymentDate: Value(pendingPaymentDate),
      reducedAt: Value(reducedAt),
      reimbursed: Value(reimbursed),
      reimbursedAmount: Value(reimbursedAmount),
      refundAmount: Value(refundAmount),
      listingTitle: Value(listingTitle),
      listingDescription: Value(listingDescription),
      archived: Value(archived),
      notes: Value(notes),
      relistedCount: Value(relistedCount),
      deletedAt: Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalItem(
      localId: serializer.fromJson<int>(json['localId']),
      serverId: serializer.fromJson<int?>(json['serverId']),
      databaseName: serializer.fromJson<String>(json['databaseName']),
      version: serializer.fromJson<int>(json['version']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      name: serializer.fromJson<String>(json['name']),
      primaryStatus: serializer.fromJson<String>(json['primaryStatus']),
      subStatus: serializer.fromJson<String>(json['subStatus']),
      listedOn: serializer.fromJson<String>(json['listedOn']),
      soldOn: serializer.fromJson<String>(json['soldOn']),
      buyerName: serializer.fromJson<String>(json['buyerName']),
      costPrice: serializer.fromJson<double>(json['costPrice']),
      salePrice: serializer.fromJson<double>(json['salePrice']),
      fees: serializer.fromJson<double>(json['fees']),
      shippingCost: serializer.fromJson<double>(json['shippingCost']),
      shippingMethod: serializer.fromJson<String>(json['shippingMethod']),
      packed: serializer.fromJson<bool>(json['packed']),
      hasPhotos: serializer.fromJson<bool>(json['hasPhotos']),
      trackingRef: serializer.fromJson<String>(json['trackingRef']),
      returnTrackingRef: serializer.fromJson<String>(json['returnTrackingRef']),
      returnShippingMethod: serializer.fromJson<String>(
        json['returnShippingMethod'],
      ),
      returnShippingCost: serializer.fromJson<double>(
        json['returnShippingCost'],
      ),
      source: serializer.fromJson<String>(json['source']),
      statusDate: serializer.fromJson<String>(json['statusDate']),
      paidDate: serializer.fromJson<String>(json['paidDate']),
      pendingPaymentDate: serializer.fromJson<String>(
        json['pendingPaymentDate'],
      ),
      reducedAt: serializer.fromJson<String>(json['reducedAt']),
      reimbursed: serializer.fromJson<bool>(json['reimbursed']),
      reimbursedAmount: serializer.fromJson<double>(json['reimbursedAmount']),
      refundAmount: serializer.fromJson<double>(json['refundAmount']),
      listingTitle: serializer.fromJson<String>(json['listingTitle']),
      listingDescription: serializer.fromJson<String>(
        json['listingDescription'],
      ),
      archived: serializer.fromJson<bool>(json['archived']),
      notes: serializer.fromJson<String>(json['notes']),
      relistedCount: serializer.fromJson<int>(json['relistedCount']),
      deletedAt: serializer.fromJson<String>(json['deletedAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localId': serializer.toJson<int>(localId),
      'serverId': serializer.toJson<int?>(serverId),
      'databaseName': serializer.toJson<String>(databaseName),
      'version': serializer.toJson<int>(version),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'name': serializer.toJson<String>(name),
      'primaryStatus': serializer.toJson<String>(primaryStatus),
      'subStatus': serializer.toJson<String>(subStatus),
      'listedOn': serializer.toJson<String>(listedOn),
      'soldOn': serializer.toJson<String>(soldOn),
      'buyerName': serializer.toJson<String>(buyerName),
      'costPrice': serializer.toJson<double>(costPrice),
      'salePrice': serializer.toJson<double>(salePrice),
      'fees': serializer.toJson<double>(fees),
      'shippingCost': serializer.toJson<double>(shippingCost),
      'shippingMethod': serializer.toJson<String>(shippingMethod),
      'packed': serializer.toJson<bool>(packed),
      'hasPhotos': serializer.toJson<bool>(hasPhotos),
      'trackingRef': serializer.toJson<String>(trackingRef),
      'returnTrackingRef': serializer.toJson<String>(returnTrackingRef),
      'returnShippingMethod': serializer.toJson<String>(returnShippingMethod),
      'returnShippingCost': serializer.toJson<double>(returnShippingCost),
      'source': serializer.toJson<String>(source),
      'statusDate': serializer.toJson<String>(statusDate),
      'paidDate': serializer.toJson<String>(paidDate),
      'pendingPaymentDate': serializer.toJson<String>(pendingPaymentDate),
      'reducedAt': serializer.toJson<String>(reducedAt),
      'reimbursed': serializer.toJson<bool>(reimbursed),
      'reimbursedAmount': serializer.toJson<double>(reimbursedAmount),
      'refundAmount': serializer.toJson<double>(refundAmount),
      'listingTitle': serializer.toJson<String>(listingTitle),
      'listingDescription': serializer.toJson<String>(listingDescription),
      'archived': serializer.toJson<bool>(archived),
      'notes': serializer.toJson<String>(notes),
      'relistedCount': serializer.toJson<int>(relistedCount),
      'deletedAt': serializer.toJson<String>(deletedAt),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  LocalItem copyWith({
    int? localId,
    Value<int?> serverId = const Value.absent(),
    String? databaseName,
    int? version,
    String? syncStatus,
    String? name,
    String? primaryStatus,
    String? subStatus,
    String? listedOn,
    String? soldOn,
    String? buyerName,
    double? costPrice,
    double? salePrice,
    double? fees,
    double? shippingCost,
    String? shippingMethod,
    bool? packed,
    bool? hasPhotos,
    String? trackingRef,
    String? returnTrackingRef,
    String? returnShippingMethod,
    double? returnShippingCost,
    String? source,
    String? statusDate,
    String? paidDate,
    String? pendingPaymentDate,
    String? reducedAt,
    bool? reimbursed,
    double? reimbursedAmount,
    double? refundAmount,
    String? listingTitle,
    String? listingDescription,
    bool? archived,
    String? notes,
    int? relistedCount,
    String? deletedAt,
    String? createdAt,
    String? updatedAt,
  }) => LocalItem(
    localId: localId ?? this.localId,
    serverId: serverId.present ? serverId.value : this.serverId,
    databaseName: databaseName ?? this.databaseName,
    version: version ?? this.version,
    syncStatus: syncStatus ?? this.syncStatus,
    name: name ?? this.name,
    primaryStatus: primaryStatus ?? this.primaryStatus,
    subStatus: subStatus ?? this.subStatus,
    listedOn: listedOn ?? this.listedOn,
    soldOn: soldOn ?? this.soldOn,
    buyerName: buyerName ?? this.buyerName,
    costPrice: costPrice ?? this.costPrice,
    salePrice: salePrice ?? this.salePrice,
    fees: fees ?? this.fees,
    shippingCost: shippingCost ?? this.shippingCost,
    shippingMethod: shippingMethod ?? this.shippingMethod,
    packed: packed ?? this.packed,
    hasPhotos: hasPhotos ?? this.hasPhotos,
    trackingRef: trackingRef ?? this.trackingRef,
    returnTrackingRef: returnTrackingRef ?? this.returnTrackingRef,
    returnShippingMethod: returnShippingMethod ?? this.returnShippingMethod,
    returnShippingCost: returnShippingCost ?? this.returnShippingCost,
    source: source ?? this.source,
    statusDate: statusDate ?? this.statusDate,
    paidDate: paidDate ?? this.paidDate,
    pendingPaymentDate: pendingPaymentDate ?? this.pendingPaymentDate,
    reducedAt: reducedAt ?? this.reducedAt,
    reimbursed: reimbursed ?? this.reimbursed,
    reimbursedAmount: reimbursedAmount ?? this.reimbursedAmount,
    refundAmount: refundAmount ?? this.refundAmount,
    listingTitle: listingTitle ?? this.listingTitle,
    listingDescription: listingDescription ?? this.listingDescription,
    archived: archived ?? this.archived,
    notes: notes ?? this.notes,
    relistedCount: relistedCount ?? this.relistedCount,
    deletedAt: deletedAt ?? this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalItem copyWithCompanion(LocalItemsCompanion data) {
    return LocalItem(
      localId: data.localId.present ? data.localId.value : this.localId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      databaseName: data.databaseName.present
          ? data.databaseName.value
          : this.databaseName,
      version: data.version.present ? data.version.value : this.version,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      name: data.name.present ? data.name.value : this.name,
      primaryStatus: data.primaryStatus.present
          ? data.primaryStatus.value
          : this.primaryStatus,
      subStatus: data.subStatus.present ? data.subStatus.value : this.subStatus,
      listedOn: data.listedOn.present ? data.listedOn.value : this.listedOn,
      soldOn: data.soldOn.present ? data.soldOn.value : this.soldOn,
      buyerName: data.buyerName.present ? data.buyerName.value : this.buyerName,
      costPrice: data.costPrice.present ? data.costPrice.value : this.costPrice,
      salePrice: data.salePrice.present ? data.salePrice.value : this.salePrice,
      fees: data.fees.present ? data.fees.value : this.fees,
      shippingCost: data.shippingCost.present
          ? data.shippingCost.value
          : this.shippingCost,
      shippingMethod: data.shippingMethod.present
          ? data.shippingMethod.value
          : this.shippingMethod,
      packed: data.packed.present ? data.packed.value : this.packed,
      hasPhotos: data.hasPhotos.present ? data.hasPhotos.value : this.hasPhotos,
      trackingRef: data.trackingRef.present
          ? data.trackingRef.value
          : this.trackingRef,
      returnTrackingRef: data.returnTrackingRef.present
          ? data.returnTrackingRef.value
          : this.returnTrackingRef,
      returnShippingMethod: data.returnShippingMethod.present
          ? data.returnShippingMethod.value
          : this.returnShippingMethod,
      returnShippingCost: data.returnShippingCost.present
          ? data.returnShippingCost.value
          : this.returnShippingCost,
      source: data.source.present ? data.source.value : this.source,
      statusDate: data.statusDate.present
          ? data.statusDate.value
          : this.statusDate,
      paidDate: data.paidDate.present ? data.paidDate.value : this.paidDate,
      pendingPaymentDate: data.pendingPaymentDate.present
          ? data.pendingPaymentDate.value
          : this.pendingPaymentDate,
      reducedAt: data.reducedAt.present ? data.reducedAt.value : this.reducedAt,
      reimbursed: data.reimbursed.present
          ? data.reimbursed.value
          : this.reimbursed,
      reimbursedAmount: data.reimbursedAmount.present
          ? data.reimbursedAmount.value
          : this.reimbursedAmount,
      refundAmount: data.refundAmount.present
          ? data.refundAmount.value
          : this.refundAmount,
      listingTitle: data.listingTitle.present
          ? data.listingTitle.value
          : this.listingTitle,
      listingDescription: data.listingDescription.present
          ? data.listingDescription.value
          : this.listingDescription,
      archived: data.archived.present ? data.archived.value : this.archived,
      notes: data.notes.present ? data.notes.value : this.notes,
      relistedCount: data.relistedCount.present
          ? data.relistedCount.value
          : this.relistedCount,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalItem(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('databaseName: $databaseName, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('name: $name, ')
          ..write('primaryStatus: $primaryStatus, ')
          ..write('subStatus: $subStatus, ')
          ..write('listedOn: $listedOn, ')
          ..write('soldOn: $soldOn, ')
          ..write('buyerName: $buyerName, ')
          ..write('costPrice: $costPrice, ')
          ..write('salePrice: $salePrice, ')
          ..write('fees: $fees, ')
          ..write('shippingCost: $shippingCost, ')
          ..write('shippingMethod: $shippingMethod, ')
          ..write('packed: $packed, ')
          ..write('hasPhotos: $hasPhotos, ')
          ..write('trackingRef: $trackingRef, ')
          ..write('returnTrackingRef: $returnTrackingRef, ')
          ..write('returnShippingMethod: $returnShippingMethod, ')
          ..write('returnShippingCost: $returnShippingCost, ')
          ..write('source: $source, ')
          ..write('statusDate: $statusDate, ')
          ..write('paidDate: $paidDate, ')
          ..write('pendingPaymentDate: $pendingPaymentDate, ')
          ..write('reducedAt: $reducedAt, ')
          ..write('reimbursed: $reimbursed, ')
          ..write('reimbursedAmount: $reimbursedAmount, ')
          ..write('refundAmount: $refundAmount, ')
          ..write('listingTitle: $listingTitle, ')
          ..write('listingDescription: $listingDescription, ')
          ..write('archived: $archived, ')
          ..write('notes: $notes, ')
          ..write('relistedCount: $relistedCount, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    localId,
    serverId,
    databaseName,
    version,
    syncStatus,
    name,
    primaryStatus,
    subStatus,
    listedOn,
    soldOn,
    buyerName,
    costPrice,
    salePrice,
    fees,
    shippingCost,
    shippingMethod,
    packed,
    hasPhotos,
    trackingRef,
    returnTrackingRef,
    returnShippingMethod,
    returnShippingCost,
    source,
    statusDate,
    paidDate,
    pendingPaymentDate,
    reducedAt,
    reimbursed,
    reimbursedAmount,
    refundAmount,
    listingTitle,
    listingDescription,
    archived,
    notes,
    relistedCount,
    deletedAt,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalItem &&
          other.localId == this.localId &&
          other.serverId == this.serverId &&
          other.databaseName == this.databaseName &&
          other.version == this.version &&
          other.syncStatus == this.syncStatus &&
          other.name == this.name &&
          other.primaryStatus == this.primaryStatus &&
          other.subStatus == this.subStatus &&
          other.listedOn == this.listedOn &&
          other.soldOn == this.soldOn &&
          other.buyerName == this.buyerName &&
          other.costPrice == this.costPrice &&
          other.salePrice == this.salePrice &&
          other.fees == this.fees &&
          other.shippingCost == this.shippingCost &&
          other.shippingMethod == this.shippingMethod &&
          other.packed == this.packed &&
          other.hasPhotos == this.hasPhotos &&
          other.trackingRef == this.trackingRef &&
          other.returnTrackingRef == this.returnTrackingRef &&
          other.returnShippingMethod == this.returnShippingMethod &&
          other.returnShippingCost == this.returnShippingCost &&
          other.source == this.source &&
          other.statusDate == this.statusDate &&
          other.paidDate == this.paidDate &&
          other.pendingPaymentDate == this.pendingPaymentDate &&
          other.reducedAt == this.reducedAt &&
          other.reimbursed == this.reimbursed &&
          other.reimbursedAmount == this.reimbursedAmount &&
          other.refundAmount == this.refundAmount &&
          other.listingTitle == this.listingTitle &&
          other.listingDescription == this.listingDescription &&
          other.archived == this.archived &&
          other.notes == this.notes &&
          other.relistedCount == this.relistedCount &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalItemsCompanion extends UpdateCompanion<LocalItem> {
  final Value<int> localId;
  final Value<int?> serverId;
  final Value<String> databaseName;
  final Value<int> version;
  final Value<String> syncStatus;
  final Value<String> name;
  final Value<String> primaryStatus;
  final Value<String> subStatus;
  final Value<String> listedOn;
  final Value<String> soldOn;
  final Value<String> buyerName;
  final Value<double> costPrice;
  final Value<double> salePrice;
  final Value<double> fees;
  final Value<double> shippingCost;
  final Value<String> shippingMethod;
  final Value<bool> packed;
  final Value<bool> hasPhotos;
  final Value<String> trackingRef;
  final Value<String> returnTrackingRef;
  final Value<String> returnShippingMethod;
  final Value<double> returnShippingCost;
  final Value<String> source;
  final Value<String> statusDate;
  final Value<String> paidDate;
  final Value<String> pendingPaymentDate;
  final Value<String> reducedAt;
  final Value<bool> reimbursed;
  final Value<double> reimbursedAmount;
  final Value<double> refundAmount;
  final Value<String> listingTitle;
  final Value<String> listingDescription;
  final Value<bool> archived;
  final Value<String> notes;
  final Value<int> relistedCount;
  final Value<String> deletedAt;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const LocalItemsCompanion({
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.databaseName = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.name = const Value.absent(),
    this.primaryStatus = const Value.absent(),
    this.subStatus = const Value.absent(),
    this.listedOn = const Value.absent(),
    this.soldOn = const Value.absent(),
    this.buyerName = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.salePrice = const Value.absent(),
    this.fees = const Value.absent(),
    this.shippingCost = const Value.absent(),
    this.shippingMethod = const Value.absent(),
    this.packed = const Value.absent(),
    this.hasPhotos = const Value.absent(),
    this.trackingRef = const Value.absent(),
    this.returnTrackingRef = const Value.absent(),
    this.returnShippingMethod = const Value.absent(),
    this.returnShippingCost = const Value.absent(),
    this.source = const Value.absent(),
    this.statusDate = const Value.absent(),
    this.paidDate = const Value.absent(),
    this.pendingPaymentDate = const Value.absent(),
    this.reducedAt = const Value.absent(),
    this.reimbursed = const Value.absent(),
    this.reimbursedAmount = const Value.absent(),
    this.refundAmount = const Value.absent(),
    this.listingTitle = const Value.absent(),
    this.listingDescription = const Value.absent(),
    this.archived = const Value.absent(),
    this.notes = const Value.absent(),
    this.relistedCount = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LocalItemsCompanion.insert({
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    required String databaseName,
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required String name,
    this.primaryStatus = const Value.absent(),
    this.subStatus = const Value.absent(),
    this.listedOn = const Value.absent(),
    this.soldOn = const Value.absent(),
    this.buyerName = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.salePrice = const Value.absent(),
    this.fees = const Value.absent(),
    this.shippingCost = const Value.absent(),
    this.shippingMethod = const Value.absent(),
    this.packed = const Value.absent(),
    this.hasPhotos = const Value.absent(),
    this.trackingRef = const Value.absent(),
    this.returnTrackingRef = const Value.absent(),
    this.returnShippingMethod = const Value.absent(),
    this.returnShippingCost = const Value.absent(),
    this.source = const Value.absent(),
    this.statusDate = const Value.absent(),
    this.paidDate = const Value.absent(),
    this.pendingPaymentDate = const Value.absent(),
    this.reducedAt = const Value.absent(),
    this.reimbursed = const Value.absent(),
    this.reimbursedAmount = const Value.absent(),
    this.refundAmount = const Value.absent(),
    this.listingTitle = const Value.absent(),
    this.listingDescription = const Value.absent(),
    this.archived = const Value.absent(),
    this.notes = const Value.absent(),
    this.relistedCount = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : databaseName = Value(databaseName),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LocalItem> custom({
    Expression<int>? localId,
    Expression<int>? serverId,
    Expression<String>? databaseName,
    Expression<int>? version,
    Expression<String>? syncStatus,
    Expression<String>? name,
    Expression<String>? primaryStatus,
    Expression<String>? subStatus,
    Expression<String>? listedOn,
    Expression<String>? soldOn,
    Expression<String>? buyerName,
    Expression<double>? costPrice,
    Expression<double>? salePrice,
    Expression<double>? fees,
    Expression<double>? shippingCost,
    Expression<String>? shippingMethod,
    Expression<bool>? packed,
    Expression<bool>? hasPhotos,
    Expression<String>? trackingRef,
    Expression<String>? returnTrackingRef,
    Expression<String>? returnShippingMethod,
    Expression<double>? returnShippingCost,
    Expression<String>? source,
    Expression<String>? statusDate,
    Expression<String>? paidDate,
    Expression<String>? pendingPaymentDate,
    Expression<String>? reducedAt,
    Expression<bool>? reimbursed,
    Expression<double>? reimbursedAmount,
    Expression<double>? refundAmount,
    Expression<String>? listingTitle,
    Expression<String>? listingDescription,
    Expression<bool>? archived,
    Expression<String>? notes,
    Expression<int>? relistedCount,
    Expression<String>? deletedAt,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (serverId != null) 'server_id': serverId,
      if (databaseName != null) 'database_name': databaseName,
      if (version != null) 'version': version,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (name != null) 'name': name,
      if (primaryStatus != null) 'primary_status': primaryStatus,
      if (subStatus != null) 'sub_status': subStatus,
      if (listedOn != null) 'listed_on': listedOn,
      if (soldOn != null) 'sold_on': soldOn,
      if (buyerName != null) 'buyer_name': buyerName,
      if (costPrice != null) 'cost_price': costPrice,
      if (salePrice != null) 'sale_price': salePrice,
      if (fees != null) 'fees': fees,
      if (shippingCost != null) 'shipping_cost': shippingCost,
      if (shippingMethod != null) 'shipping_method': shippingMethod,
      if (packed != null) 'packed': packed,
      if (hasPhotos != null) 'has_photos': hasPhotos,
      if (trackingRef != null) 'tracking_ref': trackingRef,
      if (returnTrackingRef != null) 'return_tracking_ref': returnTrackingRef,
      if (returnShippingMethod != null)
        'return_shipping_method': returnShippingMethod,
      if (returnShippingCost != null)
        'return_shipping_cost': returnShippingCost,
      if (source != null) 'source': source,
      if (statusDate != null) 'status_date': statusDate,
      if (paidDate != null) 'paid_date': paidDate,
      if (pendingPaymentDate != null)
        'pending_payment_date': pendingPaymentDate,
      if (reducedAt != null) 'reduced_at': reducedAt,
      if (reimbursed != null) 'reimbursed': reimbursed,
      if (reimbursedAmount != null) 'reimbursed_amount': reimbursedAmount,
      if (refundAmount != null) 'refund_amount': refundAmount,
      if (listingTitle != null) 'listing_title': listingTitle,
      if (listingDescription != null) 'listing_description': listingDescription,
      if (archived != null) 'archived': archived,
      if (notes != null) 'notes': notes,
      if (relistedCount != null) 'relisted_count': relistedCount,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LocalItemsCompanion copyWith({
    Value<int>? localId,
    Value<int?>? serverId,
    Value<String>? databaseName,
    Value<int>? version,
    Value<String>? syncStatus,
    Value<String>? name,
    Value<String>? primaryStatus,
    Value<String>? subStatus,
    Value<String>? listedOn,
    Value<String>? soldOn,
    Value<String>? buyerName,
    Value<double>? costPrice,
    Value<double>? salePrice,
    Value<double>? fees,
    Value<double>? shippingCost,
    Value<String>? shippingMethod,
    Value<bool>? packed,
    Value<bool>? hasPhotos,
    Value<String>? trackingRef,
    Value<String>? returnTrackingRef,
    Value<String>? returnShippingMethod,
    Value<double>? returnShippingCost,
    Value<String>? source,
    Value<String>? statusDate,
    Value<String>? paidDate,
    Value<String>? pendingPaymentDate,
    Value<String>? reducedAt,
    Value<bool>? reimbursed,
    Value<double>? reimbursedAmount,
    Value<double>? refundAmount,
    Value<String>? listingTitle,
    Value<String>? listingDescription,
    Value<bool>? archived,
    Value<String>? notes,
    Value<int>? relistedCount,
    Value<String>? deletedAt,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return LocalItemsCompanion(
      localId: localId ?? this.localId,
      serverId: serverId ?? this.serverId,
      databaseName: databaseName ?? this.databaseName,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      name: name ?? this.name,
      primaryStatus: primaryStatus ?? this.primaryStatus,
      subStatus: subStatus ?? this.subStatus,
      listedOn: listedOn ?? this.listedOn,
      soldOn: soldOn ?? this.soldOn,
      buyerName: buyerName ?? this.buyerName,
      costPrice: costPrice ?? this.costPrice,
      salePrice: salePrice ?? this.salePrice,
      fees: fees ?? this.fees,
      shippingCost: shippingCost ?? this.shippingCost,
      shippingMethod: shippingMethod ?? this.shippingMethod,
      packed: packed ?? this.packed,
      hasPhotos: hasPhotos ?? this.hasPhotos,
      trackingRef: trackingRef ?? this.trackingRef,
      returnTrackingRef: returnTrackingRef ?? this.returnTrackingRef,
      returnShippingMethod: returnShippingMethod ?? this.returnShippingMethod,
      returnShippingCost: returnShippingCost ?? this.returnShippingCost,
      source: source ?? this.source,
      statusDate: statusDate ?? this.statusDate,
      paidDate: paidDate ?? this.paidDate,
      pendingPaymentDate: pendingPaymentDate ?? this.pendingPaymentDate,
      reducedAt: reducedAt ?? this.reducedAt,
      reimbursed: reimbursed ?? this.reimbursed,
      reimbursedAmount: reimbursedAmount ?? this.reimbursedAmount,
      refundAmount: refundAmount ?? this.refundAmount,
      listingTitle: listingTitle ?? this.listingTitle,
      listingDescription: listingDescription ?? this.listingDescription,
      archived: archived ?? this.archived,
      notes: notes ?? this.notes,
      relistedCount: relistedCount ?? this.relistedCount,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (databaseName.present) {
      map['database_name'] = Variable<String>(databaseName.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (primaryStatus.present) {
      map['primary_status'] = Variable<String>(primaryStatus.value);
    }
    if (subStatus.present) {
      map['sub_status'] = Variable<String>(subStatus.value);
    }
    if (listedOn.present) {
      map['listed_on'] = Variable<String>(listedOn.value);
    }
    if (soldOn.present) {
      map['sold_on'] = Variable<String>(soldOn.value);
    }
    if (buyerName.present) {
      map['buyer_name'] = Variable<String>(buyerName.value);
    }
    if (costPrice.present) {
      map['cost_price'] = Variable<double>(costPrice.value);
    }
    if (salePrice.present) {
      map['sale_price'] = Variable<double>(salePrice.value);
    }
    if (fees.present) {
      map['fees'] = Variable<double>(fees.value);
    }
    if (shippingCost.present) {
      map['shipping_cost'] = Variable<double>(shippingCost.value);
    }
    if (shippingMethod.present) {
      map['shipping_method'] = Variable<String>(shippingMethod.value);
    }
    if (packed.present) {
      map['packed'] = Variable<bool>(packed.value);
    }
    if (hasPhotos.present) {
      map['has_photos'] = Variable<bool>(hasPhotos.value);
    }
    if (trackingRef.present) {
      map['tracking_ref'] = Variable<String>(trackingRef.value);
    }
    if (returnTrackingRef.present) {
      map['return_tracking_ref'] = Variable<String>(returnTrackingRef.value);
    }
    if (returnShippingMethod.present) {
      map['return_shipping_method'] = Variable<String>(
        returnShippingMethod.value,
      );
    }
    if (returnShippingCost.present) {
      map['return_shipping_cost'] = Variable<double>(returnShippingCost.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (statusDate.present) {
      map['status_date'] = Variable<String>(statusDate.value);
    }
    if (paidDate.present) {
      map['paid_date'] = Variable<String>(paidDate.value);
    }
    if (pendingPaymentDate.present) {
      map['pending_payment_date'] = Variable<String>(pendingPaymentDate.value);
    }
    if (reducedAt.present) {
      map['reduced_at'] = Variable<String>(reducedAt.value);
    }
    if (reimbursed.present) {
      map['reimbursed'] = Variable<bool>(reimbursed.value);
    }
    if (reimbursedAmount.present) {
      map['reimbursed_amount'] = Variable<double>(reimbursedAmount.value);
    }
    if (refundAmount.present) {
      map['refund_amount'] = Variable<double>(refundAmount.value);
    }
    if (listingTitle.present) {
      map['listing_title'] = Variable<String>(listingTitle.value);
    }
    if (listingDescription.present) {
      map['listing_description'] = Variable<String>(listingDescription.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (relistedCount.present) {
      map['relisted_count'] = Variable<int>(relistedCount.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalItemsCompanion(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('databaseName: $databaseName, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('name: $name, ')
          ..write('primaryStatus: $primaryStatus, ')
          ..write('subStatus: $subStatus, ')
          ..write('listedOn: $listedOn, ')
          ..write('soldOn: $soldOn, ')
          ..write('buyerName: $buyerName, ')
          ..write('costPrice: $costPrice, ')
          ..write('salePrice: $salePrice, ')
          ..write('fees: $fees, ')
          ..write('shippingCost: $shippingCost, ')
          ..write('shippingMethod: $shippingMethod, ')
          ..write('packed: $packed, ')
          ..write('hasPhotos: $hasPhotos, ')
          ..write('trackingRef: $trackingRef, ')
          ..write('returnTrackingRef: $returnTrackingRef, ')
          ..write('returnShippingMethod: $returnShippingMethod, ')
          ..write('returnShippingCost: $returnShippingCost, ')
          ..write('source: $source, ')
          ..write('statusDate: $statusDate, ')
          ..write('paidDate: $paidDate, ')
          ..write('pendingPaymentDate: $pendingPaymentDate, ')
          ..write('reducedAt: $reducedAt, ')
          ..write('reimbursed: $reimbursed, ')
          ..write('reimbursedAmount: $reimbursedAmount, ')
          ..write('refundAmount: $refundAmount, ')
          ..write('listingTitle: $listingTitle, ')
          ..write('listingDescription: $listingDescription, ')
          ..write('archived: $archived, ')
          ..write('notes: $notes, ')
          ..write('relistedCount: $relistedCount, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalPriceHistoryTable extends LocalPriceHistory
    with TableInfo<$LocalPriceHistoryTable, LocalPriceHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPriceHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _itemLocalIdMeta = const VerificationMeta(
    'itemLocalId',
  );
  @override
  late final GeneratedColumn<int> itemLocalId = GeneratedColumn<int>(
    'item_local_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<String> recordedAt = GeneratedColumn<String>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, itemLocalId, price, recordedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_price_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPriceHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_local_id')) {
      context.handle(
        _itemLocalIdMeta,
        itemLocalId.isAcceptableOrUnknown(
          data['item_local_id']!,
          _itemLocalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_itemLocalIdMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPriceHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPriceHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      itemLocalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_local_id'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $LocalPriceHistoryTable createAlias(String alias) {
    return $LocalPriceHistoryTable(attachedDatabase, alias);
  }
}

class LocalPriceHistoryData extends DataClass
    implements Insertable<LocalPriceHistoryData> {
  final int id;
  final int itemLocalId;
  final double price;
  final String recordedAt;
  const LocalPriceHistoryData({
    required this.id,
    required this.itemLocalId,
    required this.price,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_local_id'] = Variable<int>(itemLocalId);
    map['price'] = Variable<double>(price);
    map['recorded_at'] = Variable<String>(recordedAt);
    return map;
  }

  LocalPriceHistoryCompanion toCompanion(bool nullToAbsent) {
    return LocalPriceHistoryCompanion(
      id: Value(id),
      itemLocalId: Value(itemLocalId),
      price: Value(price),
      recordedAt: Value(recordedAt),
    );
  }

  factory LocalPriceHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPriceHistoryData(
      id: serializer.fromJson<int>(json['id']),
      itemLocalId: serializer.fromJson<int>(json['itemLocalId']),
      price: serializer.fromJson<double>(json['price']),
      recordedAt: serializer.fromJson<String>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemLocalId': serializer.toJson<int>(itemLocalId),
      'price': serializer.toJson<double>(price),
      'recordedAt': serializer.toJson<String>(recordedAt),
    };
  }

  LocalPriceHistoryData copyWith({
    int? id,
    int? itemLocalId,
    double? price,
    String? recordedAt,
  }) => LocalPriceHistoryData(
    id: id ?? this.id,
    itemLocalId: itemLocalId ?? this.itemLocalId,
    price: price ?? this.price,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  LocalPriceHistoryData copyWithCompanion(LocalPriceHistoryCompanion data) {
    return LocalPriceHistoryData(
      id: data.id.present ? data.id.value : this.id,
      itemLocalId: data.itemLocalId.present
          ? data.itemLocalId.value
          : this.itemLocalId,
      price: data.price.present ? data.price.value : this.price,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPriceHistoryData(')
          ..write('id: $id, ')
          ..write('itemLocalId: $itemLocalId, ')
          ..write('price: $price, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, itemLocalId, price, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPriceHistoryData &&
          other.id == this.id &&
          other.itemLocalId == this.itemLocalId &&
          other.price == this.price &&
          other.recordedAt == this.recordedAt);
}

class LocalPriceHistoryCompanion
    extends UpdateCompanion<LocalPriceHistoryData> {
  final Value<int> id;
  final Value<int> itemLocalId;
  final Value<double> price;
  final Value<String> recordedAt;
  const LocalPriceHistoryCompanion({
    this.id = const Value.absent(),
    this.itemLocalId = const Value.absent(),
    this.price = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  LocalPriceHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int itemLocalId,
    required double price,
    required String recordedAt,
  }) : itemLocalId = Value(itemLocalId),
       price = Value(price),
       recordedAt = Value(recordedAt);
  static Insertable<LocalPriceHistoryData> custom({
    Expression<int>? id,
    Expression<int>? itemLocalId,
    Expression<double>? price,
    Expression<String>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemLocalId != null) 'item_local_id': itemLocalId,
      if (price != null) 'price': price,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  LocalPriceHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? itemLocalId,
    Value<double>? price,
    Value<String>? recordedAt,
  }) {
    return LocalPriceHistoryCompanion(
      id: id ?? this.id,
      itemLocalId: itemLocalId ?? this.itemLocalId,
      price: price ?? this.price,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemLocalId.present) {
      map['item_local_id'] = Variable<int>(itemLocalId.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<String>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPriceHistoryCompanion(')
          ..write('id: $id, ')
          ..write('itemLocalId: $itemLocalId, ')
          ..write('price: $price, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalSaleHistoryTable extends LocalSaleHistory
    with TableInfo<$LocalSaleHistoryTable, LocalSaleHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSaleHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _itemLocalIdMeta = const VerificationMeta(
    'itemLocalId',
  );
  @override
  late final GeneratedColumn<int> itemLocalId = GeneratedColumn<int>(
    'item_local_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _soldOnMeta = const VerificationMeta('soldOn');
  @override
  late final GeneratedColumn<String> soldOn = GeneratedColumn<String>(
    'sold_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _buyerNameMeta = const VerificationMeta(
    'buyerName',
  );
  @override
  late final GeneratedColumn<String> buyerName = GeneratedColumn<String>(
    'buyer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _salePriceMeta = const VerificationMeta(
    'salePrice',
  );
  @override
  late final GeneratedColumn<double> salePrice = GeneratedColumn<double>(
    'sale_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _feesMeta = const VerificationMeta('fees');
  @override
  late final GeneratedColumn<double> fees = GeneratedColumn<double>(
    'fees',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shippingCostMeta = const VerificationMeta(
    'shippingCost',
  );
  @override
  late final GeneratedColumn<double> shippingCost = GeneratedColumn<double>(
    'shipping_cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shippingMethodMeta = const VerificationMeta(
    'shippingMethod',
  );
  @override
  late final GeneratedColumn<String> shippingMethod = GeneratedColumn<String>(
    'shipping_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _trackingRefMeta = const VerificationMeta(
    'trackingRef',
  );
  @override
  late final GeneratedColumn<String> trackingRef = GeneratedColumn<String>(
    'tracking_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _paidDateMeta = const VerificationMeta(
    'paidDate',
  );
  @override
  late final GeneratedColumn<String> paidDate = GeneratedColumn<String>(
    'paid_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _refundAmountMeta = const VerificationMeta(
    'refundAmount',
  );
  @override
  late final GeneratedColumn<double> refundAmount = GeneratedColumn<double>(
    'refund_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reimbursedMeta = const VerificationMeta(
    'reimbursed',
  );
  @override
  late final GeneratedColumn<bool> reimbursed = GeneratedColumn<bool>(
    'reimbursed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reimbursed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reimbursedAmountMeta = const VerificationMeta(
    'reimbursedAmount',
  );
  @override
  late final GeneratedColumn<double> reimbursedAmount = GeneratedColumn<double>(
    'reimbursed_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _returnShippingCostMeta =
      const VerificationMeta('returnShippingCost');
  @override
  late final GeneratedColumn<double> returnShippingCost =
      GeneratedColumn<double>(
        'return_shipping_cost',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _endedStatusMeta = const VerificationMeta(
    'endedStatus',
  );
  @override
  late final GeneratedColumn<String> endedStatus = GeneratedColumn<String>(
    'ended_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<String> endedAt = GeneratedColumn<String>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemLocalId,
    soldOn,
    buyerName,
    salePrice,
    fees,
    shippingCost,
    shippingMethod,
    trackingRef,
    paidDate,
    refundAmount,
    reimbursed,
    reimbursedAmount,
    returnShippingCost,
    endedStatus,
    endedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_sale_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSaleHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_local_id')) {
      context.handle(
        _itemLocalIdMeta,
        itemLocalId.isAcceptableOrUnknown(
          data['item_local_id']!,
          _itemLocalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_itemLocalIdMeta);
    }
    if (data.containsKey('sold_on')) {
      context.handle(
        _soldOnMeta,
        soldOn.isAcceptableOrUnknown(data['sold_on']!, _soldOnMeta),
      );
    }
    if (data.containsKey('buyer_name')) {
      context.handle(
        _buyerNameMeta,
        buyerName.isAcceptableOrUnknown(data['buyer_name']!, _buyerNameMeta),
      );
    }
    if (data.containsKey('sale_price')) {
      context.handle(
        _salePriceMeta,
        salePrice.isAcceptableOrUnknown(data['sale_price']!, _salePriceMeta),
      );
    }
    if (data.containsKey('fees')) {
      context.handle(
        _feesMeta,
        fees.isAcceptableOrUnknown(data['fees']!, _feesMeta),
      );
    }
    if (data.containsKey('shipping_cost')) {
      context.handle(
        _shippingCostMeta,
        shippingCost.isAcceptableOrUnknown(
          data['shipping_cost']!,
          _shippingCostMeta,
        ),
      );
    }
    if (data.containsKey('shipping_method')) {
      context.handle(
        _shippingMethodMeta,
        shippingMethod.isAcceptableOrUnknown(
          data['shipping_method']!,
          _shippingMethodMeta,
        ),
      );
    }
    if (data.containsKey('tracking_ref')) {
      context.handle(
        _trackingRefMeta,
        trackingRef.isAcceptableOrUnknown(
          data['tracking_ref']!,
          _trackingRefMeta,
        ),
      );
    }
    if (data.containsKey('paid_date')) {
      context.handle(
        _paidDateMeta,
        paidDate.isAcceptableOrUnknown(data['paid_date']!, _paidDateMeta),
      );
    }
    if (data.containsKey('refund_amount')) {
      context.handle(
        _refundAmountMeta,
        refundAmount.isAcceptableOrUnknown(
          data['refund_amount']!,
          _refundAmountMeta,
        ),
      );
    }
    if (data.containsKey('reimbursed')) {
      context.handle(
        _reimbursedMeta,
        reimbursed.isAcceptableOrUnknown(data['reimbursed']!, _reimbursedMeta),
      );
    }
    if (data.containsKey('reimbursed_amount')) {
      context.handle(
        _reimbursedAmountMeta,
        reimbursedAmount.isAcceptableOrUnknown(
          data['reimbursed_amount']!,
          _reimbursedAmountMeta,
        ),
      );
    }
    if (data.containsKey('return_shipping_cost')) {
      context.handle(
        _returnShippingCostMeta,
        returnShippingCost.isAcceptableOrUnknown(
          data['return_shipping_cost']!,
          _returnShippingCostMeta,
        ),
      );
    }
    if (data.containsKey('ended_status')) {
      context.handle(
        _endedStatusMeta,
        endedStatus.isAcceptableOrUnknown(
          data['ended_status']!,
          _endedStatusMeta,
        ),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSaleHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSaleHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      itemLocalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_local_id'],
      )!,
      soldOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sold_on'],
      )!,
      buyerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_name'],
      )!,
      salePrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sale_price'],
      )!,
      fees: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fees'],
      )!,
      shippingCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}shipping_cost'],
      )!,
      shippingMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shipping_method'],
      )!,
      trackingRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_ref'],
      )!,
      paidDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_date'],
      )!,
      refundAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}refund_amount'],
      )!,
      reimbursed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reimbursed'],
      )!,
      reimbursedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reimbursed_amount'],
      )!,
      returnShippingCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}return_shipping_cost'],
      )!,
      endedStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_status'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_at'],
      )!,
    );
  }

  @override
  $LocalSaleHistoryTable createAlias(String alias) {
    return $LocalSaleHistoryTable(attachedDatabase, alias);
  }
}

class LocalSaleHistoryData extends DataClass
    implements Insertable<LocalSaleHistoryData> {
  final int id;
  final int itemLocalId;
  final String soldOn;
  final String buyerName;
  final double salePrice;
  final double fees;
  final double shippingCost;
  final String shippingMethod;
  final String trackingRef;
  final String paidDate;
  final double refundAmount;
  final bool reimbursed;
  final double reimbursedAmount;
  final double returnShippingCost;
  final String endedStatus;
  final String endedAt;
  const LocalSaleHistoryData({
    required this.id,
    required this.itemLocalId,
    required this.soldOn,
    required this.buyerName,
    required this.salePrice,
    required this.fees,
    required this.shippingCost,
    required this.shippingMethod,
    required this.trackingRef,
    required this.paidDate,
    required this.refundAmount,
    required this.reimbursed,
    required this.reimbursedAmount,
    required this.returnShippingCost,
    required this.endedStatus,
    required this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_local_id'] = Variable<int>(itemLocalId);
    map['sold_on'] = Variable<String>(soldOn);
    map['buyer_name'] = Variable<String>(buyerName);
    map['sale_price'] = Variable<double>(salePrice);
    map['fees'] = Variable<double>(fees);
    map['shipping_cost'] = Variable<double>(shippingCost);
    map['shipping_method'] = Variable<String>(shippingMethod);
    map['tracking_ref'] = Variable<String>(trackingRef);
    map['paid_date'] = Variable<String>(paidDate);
    map['refund_amount'] = Variable<double>(refundAmount);
    map['reimbursed'] = Variable<bool>(reimbursed);
    map['reimbursed_amount'] = Variable<double>(reimbursedAmount);
    map['return_shipping_cost'] = Variable<double>(returnShippingCost);
    map['ended_status'] = Variable<String>(endedStatus);
    map['ended_at'] = Variable<String>(endedAt);
    return map;
  }

  LocalSaleHistoryCompanion toCompanion(bool nullToAbsent) {
    return LocalSaleHistoryCompanion(
      id: Value(id),
      itemLocalId: Value(itemLocalId),
      soldOn: Value(soldOn),
      buyerName: Value(buyerName),
      salePrice: Value(salePrice),
      fees: Value(fees),
      shippingCost: Value(shippingCost),
      shippingMethod: Value(shippingMethod),
      trackingRef: Value(trackingRef),
      paidDate: Value(paidDate),
      refundAmount: Value(refundAmount),
      reimbursed: Value(reimbursed),
      reimbursedAmount: Value(reimbursedAmount),
      returnShippingCost: Value(returnShippingCost),
      endedStatus: Value(endedStatus),
      endedAt: Value(endedAt),
    );
  }

  factory LocalSaleHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSaleHistoryData(
      id: serializer.fromJson<int>(json['id']),
      itemLocalId: serializer.fromJson<int>(json['itemLocalId']),
      soldOn: serializer.fromJson<String>(json['soldOn']),
      buyerName: serializer.fromJson<String>(json['buyerName']),
      salePrice: serializer.fromJson<double>(json['salePrice']),
      fees: serializer.fromJson<double>(json['fees']),
      shippingCost: serializer.fromJson<double>(json['shippingCost']),
      shippingMethod: serializer.fromJson<String>(json['shippingMethod']),
      trackingRef: serializer.fromJson<String>(json['trackingRef']),
      paidDate: serializer.fromJson<String>(json['paidDate']),
      refundAmount: serializer.fromJson<double>(json['refundAmount']),
      reimbursed: serializer.fromJson<bool>(json['reimbursed']),
      reimbursedAmount: serializer.fromJson<double>(json['reimbursedAmount']),
      returnShippingCost: serializer.fromJson<double>(
        json['returnShippingCost'],
      ),
      endedStatus: serializer.fromJson<String>(json['endedStatus']),
      endedAt: serializer.fromJson<String>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemLocalId': serializer.toJson<int>(itemLocalId),
      'soldOn': serializer.toJson<String>(soldOn),
      'buyerName': serializer.toJson<String>(buyerName),
      'salePrice': serializer.toJson<double>(salePrice),
      'fees': serializer.toJson<double>(fees),
      'shippingCost': serializer.toJson<double>(shippingCost),
      'shippingMethod': serializer.toJson<String>(shippingMethod),
      'trackingRef': serializer.toJson<String>(trackingRef),
      'paidDate': serializer.toJson<String>(paidDate),
      'refundAmount': serializer.toJson<double>(refundAmount),
      'reimbursed': serializer.toJson<bool>(reimbursed),
      'reimbursedAmount': serializer.toJson<double>(reimbursedAmount),
      'returnShippingCost': serializer.toJson<double>(returnShippingCost),
      'endedStatus': serializer.toJson<String>(endedStatus),
      'endedAt': serializer.toJson<String>(endedAt),
    };
  }

  LocalSaleHistoryData copyWith({
    int? id,
    int? itemLocalId,
    String? soldOn,
    String? buyerName,
    double? salePrice,
    double? fees,
    double? shippingCost,
    String? shippingMethod,
    String? trackingRef,
    String? paidDate,
    double? refundAmount,
    bool? reimbursed,
    double? reimbursedAmount,
    double? returnShippingCost,
    String? endedStatus,
    String? endedAt,
  }) => LocalSaleHistoryData(
    id: id ?? this.id,
    itemLocalId: itemLocalId ?? this.itemLocalId,
    soldOn: soldOn ?? this.soldOn,
    buyerName: buyerName ?? this.buyerName,
    salePrice: salePrice ?? this.salePrice,
    fees: fees ?? this.fees,
    shippingCost: shippingCost ?? this.shippingCost,
    shippingMethod: shippingMethod ?? this.shippingMethod,
    trackingRef: trackingRef ?? this.trackingRef,
    paidDate: paidDate ?? this.paidDate,
    refundAmount: refundAmount ?? this.refundAmount,
    reimbursed: reimbursed ?? this.reimbursed,
    reimbursedAmount: reimbursedAmount ?? this.reimbursedAmount,
    returnShippingCost: returnShippingCost ?? this.returnShippingCost,
    endedStatus: endedStatus ?? this.endedStatus,
    endedAt: endedAt ?? this.endedAt,
  );
  LocalSaleHistoryData copyWithCompanion(LocalSaleHistoryCompanion data) {
    return LocalSaleHistoryData(
      id: data.id.present ? data.id.value : this.id,
      itemLocalId: data.itemLocalId.present
          ? data.itemLocalId.value
          : this.itemLocalId,
      soldOn: data.soldOn.present ? data.soldOn.value : this.soldOn,
      buyerName: data.buyerName.present ? data.buyerName.value : this.buyerName,
      salePrice: data.salePrice.present ? data.salePrice.value : this.salePrice,
      fees: data.fees.present ? data.fees.value : this.fees,
      shippingCost: data.shippingCost.present
          ? data.shippingCost.value
          : this.shippingCost,
      shippingMethod: data.shippingMethod.present
          ? data.shippingMethod.value
          : this.shippingMethod,
      trackingRef: data.trackingRef.present
          ? data.trackingRef.value
          : this.trackingRef,
      paidDate: data.paidDate.present ? data.paidDate.value : this.paidDate,
      refundAmount: data.refundAmount.present
          ? data.refundAmount.value
          : this.refundAmount,
      reimbursed: data.reimbursed.present
          ? data.reimbursed.value
          : this.reimbursed,
      reimbursedAmount: data.reimbursedAmount.present
          ? data.reimbursedAmount.value
          : this.reimbursedAmount,
      returnShippingCost: data.returnShippingCost.present
          ? data.returnShippingCost.value
          : this.returnShippingCost,
      endedStatus: data.endedStatus.present
          ? data.endedStatus.value
          : this.endedStatus,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSaleHistoryData(')
          ..write('id: $id, ')
          ..write('itemLocalId: $itemLocalId, ')
          ..write('soldOn: $soldOn, ')
          ..write('buyerName: $buyerName, ')
          ..write('salePrice: $salePrice, ')
          ..write('fees: $fees, ')
          ..write('shippingCost: $shippingCost, ')
          ..write('shippingMethod: $shippingMethod, ')
          ..write('trackingRef: $trackingRef, ')
          ..write('paidDate: $paidDate, ')
          ..write('refundAmount: $refundAmount, ')
          ..write('reimbursed: $reimbursed, ')
          ..write('reimbursedAmount: $reimbursedAmount, ')
          ..write('returnShippingCost: $returnShippingCost, ')
          ..write('endedStatus: $endedStatus, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemLocalId,
    soldOn,
    buyerName,
    salePrice,
    fees,
    shippingCost,
    shippingMethod,
    trackingRef,
    paidDate,
    refundAmount,
    reimbursed,
    reimbursedAmount,
    returnShippingCost,
    endedStatus,
    endedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSaleHistoryData &&
          other.id == this.id &&
          other.itemLocalId == this.itemLocalId &&
          other.soldOn == this.soldOn &&
          other.buyerName == this.buyerName &&
          other.salePrice == this.salePrice &&
          other.fees == this.fees &&
          other.shippingCost == this.shippingCost &&
          other.shippingMethod == this.shippingMethod &&
          other.trackingRef == this.trackingRef &&
          other.paidDate == this.paidDate &&
          other.refundAmount == this.refundAmount &&
          other.reimbursed == this.reimbursed &&
          other.reimbursedAmount == this.reimbursedAmount &&
          other.returnShippingCost == this.returnShippingCost &&
          other.endedStatus == this.endedStatus &&
          other.endedAt == this.endedAt);
}

class LocalSaleHistoryCompanion extends UpdateCompanion<LocalSaleHistoryData> {
  final Value<int> id;
  final Value<int> itemLocalId;
  final Value<String> soldOn;
  final Value<String> buyerName;
  final Value<double> salePrice;
  final Value<double> fees;
  final Value<double> shippingCost;
  final Value<String> shippingMethod;
  final Value<String> trackingRef;
  final Value<String> paidDate;
  final Value<double> refundAmount;
  final Value<bool> reimbursed;
  final Value<double> reimbursedAmount;
  final Value<double> returnShippingCost;
  final Value<String> endedStatus;
  final Value<String> endedAt;
  const LocalSaleHistoryCompanion({
    this.id = const Value.absent(),
    this.itemLocalId = const Value.absent(),
    this.soldOn = const Value.absent(),
    this.buyerName = const Value.absent(),
    this.salePrice = const Value.absent(),
    this.fees = const Value.absent(),
    this.shippingCost = const Value.absent(),
    this.shippingMethod = const Value.absent(),
    this.trackingRef = const Value.absent(),
    this.paidDate = const Value.absent(),
    this.refundAmount = const Value.absent(),
    this.reimbursed = const Value.absent(),
    this.reimbursedAmount = const Value.absent(),
    this.returnShippingCost = const Value.absent(),
    this.endedStatus = const Value.absent(),
    this.endedAt = const Value.absent(),
  });
  LocalSaleHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int itemLocalId,
    this.soldOn = const Value.absent(),
    this.buyerName = const Value.absent(),
    this.salePrice = const Value.absent(),
    this.fees = const Value.absent(),
    this.shippingCost = const Value.absent(),
    this.shippingMethod = const Value.absent(),
    this.trackingRef = const Value.absent(),
    this.paidDate = const Value.absent(),
    this.refundAmount = const Value.absent(),
    this.reimbursed = const Value.absent(),
    this.reimbursedAmount = const Value.absent(),
    this.returnShippingCost = const Value.absent(),
    this.endedStatus = const Value.absent(),
    required String endedAt,
  }) : itemLocalId = Value(itemLocalId),
       endedAt = Value(endedAt);
  static Insertable<LocalSaleHistoryData> custom({
    Expression<int>? id,
    Expression<int>? itemLocalId,
    Expression<String>? soldOn,
    Expression<String>? buyerName,
    Expression<double>? salePrice,
    Expression<double>? fees,
    Expression<double>? shippingCost,
    Expression<String>? shippingMethod,
    Expression<String>? trackingRef,
    Expression<String>? paidDate,
    Expression<double>? refundAmount,
    Expression<bool>? reimbursed,
    Expression<double>? reimbursedAmount,
    Expression<double>? returnShippingCost,
    Expression<String>? endedStatus,
    Expression<String>? endedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemLocalId != null) 'item_local_id': itemLocalId,
      if (soldOn != null) 'sold_on': soldOn,
      if (buyerName != null) 'buyer_name': buyerName,
      if (salePrice != null) 'sale_price': salePrice,
      if (fees != null) 'fees': fees,
      if (shippingCost != null) 'shipping_cost': shippingCost,
      if (shippingMethod != null) 'shipping_method': shippingMethod,
      if (trackingRef != null) 'tracking_ref': trackingRef,
      if (paidDate != null) 'paid_date': paidDate,
      if (refundAmount != null) 'refund_amount': refundAmount,
      if (reimbursed != null) 'reimbursed': reimbursed,
      if (reimbursedAmount != null) 'reimbursed_amount': reimbursedAmount,
      if (returnShippingCost != null)
        'return_shipping_cost': returnShippingCost,
      if (endedStatus != null) 'ended_status': endedStatus,
      if (endedAt != null) 'ended_at': endedAt,
    });
  }

  LocalSaleHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? itemLocalId,
    Value<String>? soldOn,
    Value<String>? buyerName,
    Value<double>? salePrice,
    Value<double>? fees,
    Value<double>? shippingCost,
    Value<String>? shippingMethod,
    Value<String>? trackingRef,
    Value<String>? paidDate,
    Value<double>? refundAmount,
    Value<bool>? reimbursed,
    Value<double>? reimbursedAmount,
    Value<double>? returnShippingCost,
    Value<String>? endedStatus,
    Value<String>? endedAt,
  }) {
    return LocalSaleHistoryCompanion(
      id: id ?? this.id,
      itemLocalId: itemLocalId ?? this.itemLocalId,
      soldOn: soldOn ?? this.soldOn,
      buyerName: buyerName ?? this.buyerName,
      salePrice: salePrice ?? this.salePrice,
      fees: fees ?? this.fees,
      shippingCost: shippingCost ?? this.shippingCost,
      shippingMethod: shippingMethod ?? this.shippingMethod,
      trackingRef: trackingRef ?? this.trackingRef,
      paidDate: paidDate ?? this.paidDate,
      refundAmount: refundAmount ?? this.refundAmount,
      reimbursed: reimbursed ?? this.reimbursed,
      reimbursedAmount: reimbursedAmount ?? this.reimbursedAmount,
      returnShippingCost: returnShippingCost ?? this.returnShippingCost,
      endedStatus: endedStatus ?? this.endedStatus,
      endedAt: endedAt ?? this.endedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemLocalId.present) {
      map['item_local_id'] = Variable<int>(itemLocalId.value);
    }
    if (soldOn.present) {
      map['sold_on'] = Variable<String>(soldOn.value);
    }
    if (buyerName.present) {
      map['buyer_name'] = Variable<String>(buyerName.value);
    }
    if (salePrice.present) {
      map['sale_price'] = Variable<double>(salePrice.value);
    }
    if (fees.present) {
      map['fees'] = Variable<double>(fees.value);
    }
    if (shippingCost.present) {
      map['shipping_cost'] = Variable<double>(shippingCost.value);
    }
    if (shippingMethod.present) {
      map['shipping_method'] = Variable<String>(shippingMethod.value);
    }
    if (trackingRef.present) {
      map['tracking_ref'] = Variable<String>(trackingRef.value);
    }
    if (paidDate.present) {
      map['paid_date'] = Variable<String>(paidDate.value);
    }
    if (refundAmount.present) {
      map['refund_amount'] = Variable<double>(refundAmount.value);
    }
    if (reimbursed.present) {
      map['reimbursed'] = Variable<bool>(reimbursed.value);
    }
    if (reimbursedAmount.present) {
      map['reimbursed_amount'] = Variable<double>(reimbursedAmount.value);
    }
    if (returnShippingCost.present) {
      map['return_shipping_cost'] = Variable<double>(returnShippingCost.value);
    }
    if (endedStatus.present) {
      map['ended_status'] = Variable<String>(endedStatus.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(endedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSaleHistoryCompanion(')
          ..write('id: $id, ')
          ..write('itemLocalId: $itemLocalId, ')
          ..write('soldOn: $soldOn, ')
          ..write('buyerName: $buyerName, ')
          ..write('salePrice: $salePrice, ')
          ..write('fees: $fees, ')
          ..write('shippingCost: $shippingCost, ')
          ..write('shippingMethod: $shippingMethod, ')
          ..write('trackingRef: $trackingRef, ')
          ..write('paidDate: $paidDate, ')
          ..write('refundAmount: $refundAmount, ')
          ..write('reimbursed: $reimbursed, ')
          ..write('reimbursedAmount: $reimbursedAmount, ')
          ..write('returnShippingCost: $returnShippingCost, ')
          ..write('endedStatus: $endedStatus, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalActivityLogTable extends LocalActivityLog
    with TableInfo<$LocalActivityLogTable, LocalActivityLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalActivityLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _itemLocalIdMeta = const VerificationMeta(
    'itemLocalId',
  );
  @override
  late final GeneratedColumn<int> itemLocalId = GeneratedColumn<int>(
    'item_local_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, itemLocalId, note, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_activity_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalActivityLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_local_id')) {
      context.handle(
        _itemLocalIdMeta,
        itemLocalId.isAcceptableOrUnknown(
          data['item_local_id']!,
          _itemLocalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_itemLocalIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalActivityLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalActivityLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      itemLocalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_local_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LocalActivityLogTable createAlias(String alias) {
    return $LocalActivityLogTable(attachedDatabase, alias);
  }
}

class LocalActivityLogData extends DataClass
    implements Insertable<LocalActivityLogData> {
  final int id;
  final int itemLocalId;
  final String note;
  final String createdAt;
  const LocalActivityLogData({
    required this.id,
    required this.itemLocalId,
    required this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_local_id'] = Variable<int>(itemLocalId);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  LocalActivityLogCompanion toCompanion(bool nullToAbsent) {
    return LocalActivityLogCompanion(
      id: Value(id),
      itemLocalId: Value(itemLocalId),
      note: Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory LocalActivityLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalActivityLogData(
      id: serializer.fromJson<int>(json['id']),
      itemLocalId: serializer.fromJson<int>(json['itemLocalId']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemLocalId': serializer.toJson<int>(itemLocalId),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  LocalActivityLogData copyWith({
    int? id,
    int? itemLocalId,
    String? note,
    String? createdAt,
  }) => LocalActivityLogData(
    id: id ?? this.id,
    itemLocalId: itemLocalId ?? this.itemLocalId,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalActivityLogData copyWithCompanion(LocalActivityLogCompanion data) {
    return LocalActivityLogData(
      id: data.id.present ? data.id.value : this.id,
      itemLocalId: data.itemLocalId.present
          ? data.itemLocalId.value
          : this.itemLocalId,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalActivityLogData(')
          ..write('id: $id, ')
          ..write('itemLocalId: $itemLocalId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, itemLocalId, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalActivityLogData &&
          other.id == this.id &&
          other.itemLocalId == this.itemLocalId &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class LocalActivityLogCompanion extends UpdateCompanion<LocalActivityLogData> {
  final Value<int> id;
  final Value<int> itemLocalId;
  final Value<String> note;
  final Value<String> createdAt;
  const LocalActivityLogCompanion({
    this.id = const Value.absent(),
    this.itemLocalId = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LocalActivityLogCompanion.insert({
    this.id = const Value.absent(),
    required int itemLocalId,
    required String note,
    required String createdAt,
  }) : itemLocalId = Value(itemLocalId),
       note = Value(note),
       createdAt = Value(createdAt);
  static Insertable<LocalActivityLogData> custom({
    Expression<int>? id,
    Expression<int>? itemLocalId,
    Expression<String>? note,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemLocalId != null) 'item_local_id': itemLocalId,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LocalActivityLogCompanion copyWith({
    Value<int>? id,
    Value<int>? itemLocalId,
    Value<String>? note,
    Value<String>? createdAt,
  }) {
    return LocalActivityLogCompanion(
      id: id ?? this.id,
      itemLocalId: itemLocalId ?? this.itemLocalId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemLocalId.present) {
      map['item_local_id'] = Variable<int>(itemLocalId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalActivityLogCompanion(')
          ..write('id: $id, ')
          ..write('itemLocalId: $itemLocalId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LocalExpensesTable extends LocalExpenses
    with TableInfo<$LocalExpensesTable, LocalExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _databaseNameMeta = const VerificationMeta(
    'databaseName',
  );
  @override
  late final GeneratedColumn<String> databaseName = GeneratedColumn<String>(
    'database_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _expenseDateMeta = const VerificationMeta(
    'expenseDate',
  );
  @override
  late final GeneratedColumn<String> expenseDate = GeneratedColumn<String>(
    'expense_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    serverId,
    databaseName,
    version,
    syncStatus,
    description,
    category,
    amount,
    expenseDate,
    notes,
    deletedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalExpense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('database_name')) {
      context.handle(
        _databaseNameMeta,
        databaseName.isAcceptableOrUnknown(
          data['database_name']!,
          _databaseNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_databaseNameMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('expense_date')) {
      context.handle(
        _expenseDateMeta,
        expenseDate.isAcceptableOrUnknown(
          data['expense_date']!,
          _expenseDateMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  LocalExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalExpense(
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      databaseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}database_name'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      expenseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expense_date'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalExpensesTable createAlias(String alias) {
    return $LocalExpensesTable(attachedDatabase, alias);
  }
}

class LocalExpense extends DataClass implements Insertable<LocalExpense> {
  final int localId;
  final int? serverId;
  final String databaseName;
  final int version;
  final String syncStatus;
  final String description;
  final String category;
  final double amount;
  final String expenseDate;
  final String notes;
  final String deletedAt;
  final String createdAt;
  final String updatedAt;
  const LocalExpense({
    required this.localId,
    this.serverId,
    required this.databaseName,
    required this.version,
    required this.syncStatus,
    required this.description,
    required this.category,
    required this.amount,
    required this.expenseDate,
    required this.notes,
    required this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_id'] = Variable<int>(localId);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['database_name'] = Variable<String>(databaseName);
    map['version'] = Variable<int>(version);
    map['sync_status'] = Variable<String>(syncStatus);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<double>(amount);
    map['expense_date'] = Variable<String>(expenseDate);
    map['notes'] = Variable<String>(notes);
    map['deleted_at'] = Variable<String>(deletedAt);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  LocalExpensesCompanion toCompanion(bool nullToAbsent) {
    return LocalExpensesCompanion(
      localId: Value(localId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      databaseName: Value(databaseName),
      version: Value(version),
      syncStatus: Value(syncStatus),
      description: Value(description),
      category: Value(category),
      amount: Value(amount),
      expenseDate: Value(expenseDate),
      notes: Value(notes),
      deletedAt: Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalExpense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalExpense(
      localId: serializer.fromJson<int>(json['localId']),
      serverId: serializer.fromJson<int?>(json['serverId']),
      databaseName: serializer.fromJson<String>(json['databaseName']),
      version: serializer.fromJson<int>(json['version']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<double>(json['amount']),
      expenseDate: serializer.fromJson<String>(json['expenseDate']),
      notes: serializer.fromJson<String>(json['notes']),
      deletedAt: serializer.fromJson<String>(json['deletedAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localId': serializer.toJson<int>(localId),
      'serverId': serializer.toJson<int?>(serverId),
      'databaseName': serializer.toJson<String>(databaseName),
      'version': serializer.toJson<int>(version),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<double>(amount),
      'expenseDate': serializer.toJson<String>(expenseDate),
      'notes': serializer.toJson<String>(notes),
      'deletedAt': serializer.toJson<String>(deletedAt),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  LocalExpense copyWith({
    int? localId,
    Value<int?> serverId = const Value.absent(),
    String? databaseName,
    int? version,
    String? syncStatus,
    String? description,
    String? category,
    double? amount,
    String? expenseDate,
    String? notes,
    String? deletedAt,
    String? createdAt,
    String? updatedAt,
  }) => LocalExpense(
    localId: localId ?? this.localId,
    serverId: serverId.present ? serverId.value : this.serverId,
    databaseName: databaseName ?? this.databaseName,
    version: version ?? this.version,
    syncStatus: syncStatus ?? this.syncStatus,
    description: description ?? this.description,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    expenseDate: expenseDate ?? this.expenseDate,
    notes: notes ?? this.notes,
    deletedAt: deletedAt ?? this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalExpense copyWithCompanion(LocalExpensesCompanion data) {
    return LocalExpense(
      localId: data.localId.present ? data.localId.value : this.localId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      databaseName: data.databaseName.present
          ? data.databaseName.value
          : this.databaseName,
      version: data.version.present ? data.version.value : this.version,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      expenseDate: data.expenseDate.present
          ? data.expenseDate.value
          : this.expenseDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalExpense(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('databaseName: $databaseName, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('expenseDate: $expenseDate, ')
          ..write('notes: $notes, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    localId,
    serverId,
    databaseName,
    version,
    syncStatus,
    description,
    category,
    amount,
    expenseDate,
    notes,
    deletedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalExpense &&
          other.localId == this.localId &&
          other.serverId == this.serverId &&
          other.databaseName == this.databaseName &&
          other.version == this.version &&
          other.syncStatus == this.syncStatus &&
          other.description == this.description &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.expenseDate == this.expenseDate &&
          other.notes == this.notes &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalExpensesCompanion extends UpdateCompanion<LocalExpense> {
  final Value<int> localId;
  final Value<int?> serverId;
  final Value<String> databaseName;
  final Value<int> version;
  final Value<String> syncStatus;
  final Value<String> description;
  final Value<String> category;
  final Value<double> amount;
  final Value<String> expenseDate;
  final Value<String> notes;
  final Value<String> deletedAt;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const LocalExpensesCompanion({
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.databaseName = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.expenseDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LocalExpensesCompanion.insert({
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    required String databaseName,
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.expenseDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : databaseName = Value(databaseName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LocalExpense> custom({
    Expression<int>? localId,
    Expression<int>? serverId,
    Expression<String>? databaseName,
    Expression<int>? version,
    Expression<String>? syncStatus,
    Expression<String>? description,
    Expression<String>? category,
    Expression<double>? amount,
    Expression<String>? expenseDate,
    Expression<String>? notes,
    Expression<String>? deletedAt,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (serverId != null) 'server_id': serverId,
      if (databaseName != null) 'database_name': databaseName,
      if (version != null) 'version': version,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (expenseDate != null) 'expense_date': expenseDate,
      if (notes != null) 'notes': notes,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LocalExpensesCompanion copyWith({
    Value<int>? localId,
    Value<int?>? serverId,
    Value<String>? databaseName,
    Value<int>? version,
    Value<String>? syncStatus,
    Value<String>? description,
    Value<String>? category,
    Value<double>? amount,
    Value<String>? expenseDate,
    Value<String>? notes,
    Value<String>? deletedAt,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return LocalExpensesCompanion(
      localId: localId ?? this.localId,
      serverId: serverId ?? this.serverId,
      databaseName: databaseName ?? this.databaseName,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      description: description ?? this.description,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      expenseDate: expenseDate ?? this.expenseDate,
      notes: notes ?? this.notes,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (databaseName.present) {
      map['database_name'] = Variable<String>(databaseName.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (expenseDate.present) {
      map['expense_date'] = Variable<String>(expenseDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalExpensesCompanion(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('databaseName: $databaseName, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('expenseDate: $expenseDate, ')
          ..write('notes: $notes, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalTemplatesTable extends LocalTemplates
    with TableInfo<$LocalTemplatesTable, LocalTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _databaseNameMeta = const VerificationMeta(
    'databaseName',
  );
  @override
  late final GeneratedColumn<String> databaseName = GeneratedColumn<String>(
    'database_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _templateTextMeta = const VerificationMeta(
    'templateText',
  );
  @override
  late final GeneratedColumn<String> templateText = GeneratedColumn<String>(
    'template_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    serverId,
    databaseName,
    version,
    syncStatus,
    category,
    templateText,
    deletedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('database_name')) {
      context.handle(
        _databaseNameMeta,
        databaseName.isAcceptableOrUnknown(
          data['database_name']!,
          _databaseNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_databaseNameMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('template_text')) {
      context.handle(
        _templateTextMeta,
        templateText.isAcceptableOrUnknown(
          data['template_text']!,
          _templateTextMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  LocalTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTemplate(
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      databaseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}database_name'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      templateText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_text'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LocalTemplatesTable createAlias(String alias) {
    return $LocalTemplatesTable(attachedDatabase, alias);
  }
}

class LocalTemplate extends DataClass implements Insertable<LocalTemplate> {
  final int localId;
  final int? serverId;
  final String databaseName;
  final int version;
  final String syncStatus;
  final String category;
  final String templateText;
  final String deletedAt;
  final String createdAt;
  const LocalTemplate({
    required this.localId,
    this.serverId,
    required this.databaseName,
    required this.version,
    required this.syncStatus,
    required this.category,
    required this.templateText,
    required this.deletedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_id'] = Variable<int>(localId);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['database_name'] = Variable<String>(databaseName);
    map['version'] = Variable<int>(version);
    map['sync_status'] = Variable<String>(syncStatus);
    map['category'] = Variable<String>(category);
    map['template_text'] = Variable<String>(templateText);
    map['deleted_at'] = Variable<String>(deletedAt);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  LocalTemplatesCompanion toCompanion(bool nullToAbsent) {
    return LocalTemplatesCompanion(
      localId: Value(localId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      databaseName: Value(databaseName),
      version: Value(version),
      syncStatus: Value(syncStatus),
      category: Value(category),
      templateText: Value(templateText),
      deletedAt: Value(deletedAt),
      createdAt: Value(createdAt),
    );
  }

  factory LocalTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTemplate(
      localId: serializer.fromJson<int>(json['localId']),
      serverId: serializer.fromJson<int?>(json['serverId']),
      databaseName: serializer.fromJson<String>(json['databaseName']),
      version: serializer.fromJson<int>(json['version']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      category: serializer.fromJson<String>(json['category']),
      templateText: serializer.fromJson<String>(json['templateText']),
      deletedAt: serializer.fromJson<String>(json['deletedAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localId': serializer.toJson<int>(localId),
      'serverId': serializer.toJson<int?>(serverId),
      'databaseName': serializer.toJson<String>(databaseName),
      'version': serializer.toJson<int>(version),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'category': serializer.toJson<String>(category),
      'templateText': serializer.toJson<String>(templateText),
      'deletedAt': serializer.toJson<String>(deletedAt),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  LocalTemplate copyWith({
    int? localId,
    Value<int?> serverId = const Value.absent(),
    String? databaseName,
    int? version,
    String? syncStatus,
    String? category,
    String? templateText,
    String? deletedAt,
    String? createdAt,
  }) => LocalTemplate(
    localId: localId ?? this.localId,
    serverId: serverId.present ? serverId.value : this.serverId,
    databaseName: databaseName ?? this.databaseName,
    version: version ?? this.version,
    syncStatus: syncStatus ?? this.syncStatus,
    category: category ?? this.category,
    templateText: templateText ?? this.templateText,
    deletedAt: deletedAt ?? this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalTemplate copyWithCompanion(LocalTemplatesCompanion data) {
    return LocalTemplate(
      localId: data.localId.present ? data.localId.value : this.localId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      databaseName: data.databaseName.present
          ? data.databaseName.value
          : this.databaseName,
      version: data.version.present ? data.version.value : this.version,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      category: data.category.present ? data.category.value : this.category,
      templateText: data.templateText.present
          ? data.templateText.value
          : this.templateText,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTemplate(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('databaseName: $databaseName, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('category: $category, ')
          ..write('templateText: $templateText, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    localId,
    serverId,
    databaseName,
    version,
    syncStatus,
    category,
    templateText,
    deletedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTemplate &&
          other.localId == this.localId &&
          other.serverId == this.serverId &&
          other.databaseName == this.databaseName &&
          other.version == this.version &&
          other.syncStatus == this.syncStatus &&
          other.category == this.category &&
          other.templateText == this.templateText &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt);
}

class LocalTemplatesCompanion extends UpdateCompanion<LocalTemplate> {
  final Value<int> localId;
  final Value<int?> serverId;
  final Value<String> databaseName;
  final Value<int> version;
  final Value<String> syncStatus;
  final Value<String> category;
  final Value<String> templateText;
  final Value<String> deletedAt;
  final Value<String> createdAt;
  const LocalTemplatesCompanion({
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.databaseName = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.category = const Value.absent(),
    this.templateText = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LocalTemplatesCompanion.insert({
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    required String databaseName,
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.category = const Value.absent(),
    this.templateText = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String createdAt,
  }) : databaseName = Value(databaseName),
       createdAt = Value(createdAt);
  static Insertable<LocalTemplate> custom({
    Expression<int>? localId,
    Expression<int>? serverId,
    Expression<String>? databaseName,
    Expression<int>? version,
    Expression<String>? syncStatus,
    Expression<String>? category,
    Expression<String>? templateText,
    Expression<String>? deletedAt,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (serverId != null) 'server_id': serverId,
      if (databaseName != null) 'database_name': databaseName,
      if (version != null) 'version': version,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (category != null) 'category': category,
      if (templateText != null) 'template_text': templateText,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LocalTemplatesCompanion copyWith({
    Value<int>? localId,
    Value<int?>? serverId,
    Value<String>? databaseName,
    Value<int>? version,
    Value<String>? syncStatus,
    Value<String>? category,
    Value<String>? templateText,
    Value<String>? deletedAt,
    Value<String>? createdAt,
  }) {
    return LocalTemplatesCompanion(
      localId: localId ?? this.localId,
      serverId: serverId ?? this.serverId,
      databaseName: databaseName ?? this.databaseName,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      category: category ?? this.category,
      templateText: templateText ?? this.templateText,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (databaseName.present) {
      map['database_name'] = Variable<String>(databaseName.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (templateText.present) {
      map['template_text'] = Variable<String>(templateText.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalTemplatesCompanion(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('databaseName: $databaseName, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('category: $category, ')
          ..write('templateText: $templateText, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LocalSettingsTable extends LocalSettings
    with TableInfo<$LocalSettingsTable, LocalSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _databaseNameMeta = const VerificationMeta(
    'databaseName',
  );
  @override
  late final GeneratedColumn<String> databaseName = GeneratedColumn<String>(
    'database_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawMeta = const VerificationMeta('raw');
  @override
  late final GeneratedColumn<String> raw = GeneratedColumn<String>(
    'raw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    databaseName,
    raw,
    version,
    syncStatus,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('database_name')) {
      context.handle(
        _databaseNameMeta,
        databaseName.isAcceptableOrUnknown(
          data['database_name']!,
          _databaseNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_databaseNameMeta);
    }
    if (data.containsKey('raw')) {
      context.handle(
        _rawMeta,
        raw.isAcceptableOrUnknown(data['raw']!, _rawMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {databaseName};
  @override
  LocalSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSetting(
      databaseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}database_name'],
      )!,
      raw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalSettingsTable createAlias(String alias) {
    return $LocalSettingsTable(attachedDatabase, alias);
  }
}

class LocalSetting extends DataClass implements Insertable<LocalSetting> {
  final String databaseName;
  final String raw;
  final int version;
  final String syncStatus;
  final String updatedAt;
  const LocalSetting({
    required this.databaseName,
    required this.raw,
    required this.version,
    required this.syncStatus,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['database_name'] = Variable<String>(databaseName);
    map['raw'] = Variable<String>(raw);
    map['version'] = Variable<int>(version);
    map['sync_status'] = Variable<String>(syncStatus);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  LocalSettingsCompanion toCompanion(bool nullToAbsent) {
    return LocalSettingsCompanion(
      databaseName: Value(databaseName),
      raw: Value(raw),
      version: Value(version),
      syncStatus: Value(syncStatus),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSetting(
      databaseName: serializer.fromJson<String>(json['databaseName']),
      raw: serializer.fromJson<String>(json['raw']),
      version: serializer.fromJson<int>(json['version']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'databaseName': serializer.toJson<String>(databaseName),
      'raw': serializer.toJson<String>(raw),
      'version': serializer.toJson<int>(version),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  LocalSetting copyWith({
    String? databaseName,
    String? raw,
    int? version,
    String? syncStatus,
    String? updatedAt,
  }) => LocalSetting(
    databaseName: databaseName ?? this.databaseName,
    raw: raw ?? this.raw,
    version: version ?? this.version,
    syncStatus: syncStatus ?? this.syncStatus,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalSetting copyWithCompanion(LocalSettingsCompanion data) {
    return LocalSetting(
      databaseName: data.databaseName.present
          ? data.databaseName.value
          : this.databaseName,
      raw: data.raw.present ? data.raw.value : this.raw,
      version: data.version.present ? data.version.value : this.version,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSetting(')
          ..write('databaseName: $databaseName, ')
          ..write('raw: $raw, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(databaseName, raw, version, syncStatus, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSetting &&
          other.databaseName == this.databaseName &&
          other.raw == this.raw &&
          other.version == this.version &&
          other.syncStatus == this.syncStatus &&
          other.updatedAt == this.updatedAt);
}

class LocalSettingsCompanion extends UpdateCompanion<LocalSetting> {
  final Value<String> databaseName;
  final Value<String> raw;
  final Value<int> version;
  final Value<String> syncStatus;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const LocalSettingsCompanion({
    this.databaseName = const Value.absent(),
    this.raw = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSettingsCompanion.insert({
    required String databaseName,
    this.raw = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : databaseName = Value(databaseName);
  static Insertable<LocalSetting> custom({
    Expression<String>? databaseName,
    Expression<String>? raw,
    Expression<int>? version,
    Expression<String>? syncStatus,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (databaseName != null) 'database_name': databaseName,
      if (raw != null) 'raw': raw,
      if (version != null) 'version': version,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSettingsCompanion copyWith({
    Value<String>? databaseName,
    Value<String>? raw,
    Value<int>? version,
    Value<String>? syncStatus,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalSettingsCompanion(
      databaseName: databaseName ?? this.databaseName,
      raw: raw ?? this.raw,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (databaseName.present) {
      map['database_name'] = Variable<String>(databaseName.value);
    }
    if (raw.present) {
      map['raw'] = Variable<String>(raw.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSettingsCompanion(')
          ..write('databaseName: $databaseName, ')
          ..write('raw: $raw, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemoteCacheTable extends RemoteCache
    with TableInfo<$RemoteCacheTable, RemoteCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemoteCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _databaseNameMeta = const VerificationMeta(
    'databaseName',
  );
  @override
  late final GeneratedColumn<String> databaseName = GeneratedColumn<String>(
    'database_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<String> fetchedAt = GeneratedColumn<String>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    databaseName,
    cacheKey,
    payload,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'remote_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<RemoteCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('database_name')) {
      context.handle(
        _databaseNameMeta,
        databaseName.isAcceptableOrUnknown(
          data['database_name']!,
          _databaseNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_databaseNameMeta);
    }
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {databaseName, cacheKey};
  @override
  RemoteCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RemoteCacheData(
      databaseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}database_name'],
      )!,
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $RemoteCacheTable createAlias(String alias) {
    return $RemoteCacheTable(attachedDatabase, alias);
  }
}

class RemoteCacheData extends DataClass implements Insertable<RemoteCacheData> {
  final String databaseName;
  final String cacheKey;
  final String payload;
  final String fetchedAt;
  const RemoteCacheData({
    required this.databaseName,
    required this.cacheKey,
    required this.payload,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['database_name'] = Variable<String>(databaseName);
    map['cache_key'] = Variable<String>(cacheKey);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<String>(fetchedAt);
    return map;
  }

  RemoteCacheCompanion toCompanion(bool nullToAbsent) {
    return RemoteCacheCompanion(
      databaseName: Value(databaseName),
      cacheKey: Value(cacheKey),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory RemoteCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RemoteCacheData(
      databaseName: serializer.fromJson<String>(json['databaseName']),
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<String>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'databaseName': serializer.toJson<String>(databaseName),
      'cacheKey': serializer.toJson<String>(cacheKey),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<String>(fetchedAt),
    };
  }

  RemoteCacheData copyWith({
    String? databaseName,
    String? cacheKey,
    String? payload,
    String? fetchedAt,
  }) => RemoteCacheData(
    databaseName: databaseName ?? this.databaseName,
    cacheKey: cacheKey ?? this.cacheKey,
    payload: payload ?? this.payload,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  RemoteCacheData copyWithCompanion(RemoteCacheCompanion data) {
    return RemoteCacheData(
      databaseName: data.databaseName.present
          ? data.databaseName.value
          : this.databaseName,
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RemoteCacheData(')
          ..write('databaseName: $databaseName, ')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(databaseName, cacheKey, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RemoteCacheData &&
          other.databaseName == this.databaseName &&
          other.cacheKey == this.cacheKey &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class RemoteCacheCompanion extends UpdateCompanion<RemoteCacheData> {
  final Value<String> databaseName;
  final Value<String> cacheKey;
  final Value<String> payload;
  final Value<String> fetchedAt;
  final Value<int> rowid;
  const RemoteCacheCompanion({
    this.databaseName = const Value.absent(),
    this.cacheKey = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemoteCacheCompanion.insert({
    required String databaseName,
    required String cacheKey,
    required String payload,
    required String fetchedAt,
    this.rowid = const Value.absent(),
  }) : databaseName = Value(databaseName),
       cacheKey = Value(cacheKey),
       payload = Value(payload),
       fetchedAt = Value(fetchedAt);
  static Insertable<RemoteCacheData> custom({
    Expression<String>? databaseName,
    Expression<String>? cacheKey,
    Expression<String>? payload,
    Expression<String>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (databaseName != null) 'database_name': databaseName,
      if (cacheKey != null) 'cache_key': cacheKey,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemoteCacheCompanion copyWith({
    Value<String>? databaseName,
    Value<String>? cacheKey,
    Value<String>? payload,
    Value<String>? fetchedAt,
    Value<int>? rowid,
  }) {
    return RemoteCacheCompanion(
      databaseName: databaseName ?? this.databaseName,
      cacheKey: cacheKey ?? this.cacheKey,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (databaseName.present) {
      map['database_name'] = Variable<String>(databaseName.value);
    }
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<String>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemoteCacheCompanion(')
          ..write('databaseName: $databaseName, ')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxEntriesTable extends SyncOutboxEntries
    with TableInfo<$SyncOutboxEntriesTable, SyncOutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _resourceTypeMeta = const VerificationMeta(
    'resourceType',
  );
  @override
  late final GeneratedColumn<String> resourceType = GeneratedColumn<String>(
    'resource_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opTypeMeta = const VerificationMeta('opType');
  @override
  late final GeneratedColumn<String> opType = GeneratedColumn<String>(
    'op_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
    'base_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _databaseNameMeta = const VerificationMeta(
    'databaseName',
  );
  @override
  late final GeneratedColumn<String> databaseName = GeneratedColumn<String>(
    'database_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resourceType,
    localId,
    opType,
    payload,
    baseVersion,
    status,
    lastError,
    createdAt,
    databaseName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('resource_type')) {
      context.handle(
        _resourceTypeMeta,
        resourceType.isAcceptableOrUnknown(
          data['resource_type']!,
          _resourceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resourceTypeMeta);
    }
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('op_type')) {
      context.handle(
        _opTypeMeta,
        opType.isAcceptableOrUnknown(data['op_type']!, _opTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_opTypeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('database_name')) {
      context.handle(
        _databaseNameMeta,
        databaseName.isAcceptableOrUnknown(
          data['database_name']!,
          _databaseNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      resourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_type'],
      )!,
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      opType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_type'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_version'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      databaseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}database_name'],
      )!,
    );
  }

  @override
  $SyncOutboxEntriesTable createAlias(String alias) {
    return $SyncOutboxEntriesTable(attachedDatabase, alias);
  }
}

class SyncOutboxEntry extends DataClass implements Insertable<SyncOutboxEntry> {
  final int id;
  final String resourceType;
  final int localId;
  final String opType;
  final String payload;
  final int? baseVersion;
  final String status;
  final String? lastError;
  final String createdAt;
  final String databaseName;
  const SyncOutboxEntry({
    required this.id,
    required this.resourceType,
    required this.localId,
    required this.opType,
    required this.payload,
    this.baseVersion,
    required this.status,
    this.lastError,
    required this.createdAt,
    required this.databaseName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['resource_type'] = Variable<String>(resourceType);
    map['local_id'] = Variable<int>(localId);
    map['op_type'] = Variable<String>(opType);
    map['payload'] = Variable<String>(payload);
    if (!nullToAbsent || baseVersion != null) {
      map['base_version'] = Variable<int>(baseVersion);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['database_name'] = Variable<String>(databaseName);
    return map;
  }

  SyncOutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxEntriesCompanion(
      id: Value(id),
      resourceType: Value(resourceType),
      localId: Value(localId),
      opType: Value(opType),
      payload: Value(payload),
      baseVersion: baseVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(baseVersion),
      status: Value(status),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      databaseName: Value(databaseName),
    );
  }

  factory SyncOutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      resourceType: serializer.fromJson<String>(json['resourceType']),
      localId: serializer.fromJson<int>(json['localId']),
      opType: serializer.fromJson<String>(json['opType']),
      payload: serializer.fromJson<String>(json['payload']),
      baseVersion: serializer.fromJson<int?>(json['baseVersion']),
      status: serializer.fromJson<String>(json['status']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      databaseName: serializer.fromJson<String>(json['databaseName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'resourceType': serializer.toJson<String>(resourceType),
      'localId': serializer.toJson<int>(localId),
      'opType': serializer.toJson<String>(opType),
      'payload': serializer.toJson<String>(payload),
      'baseVersion': serializer.toJson<int?>(baseVersion),
      'status': serializer.toJson<String>(status),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<String>(createdAt),
      'databaseName': serializer.toJson<String>(databaseName),
    };
  }

  SyncOutboxEntry copyWith({
    int? id,
    String? resourceType,
    int? localId,
    String? opType,
    String? payload,
    Value<int?> baseVersion = const Value.absent(),
    String? status,
    Value<String?> lastError = const Value.absent(),
    String? createdAt,
    String? databaseName,
  }) => SyncOutboxEntry(
    id: id ?? this.id,
    resourceType: resourceType ?? this.resourceType,
    localId: localId ?? this.localId,
    opType: opType ?? this.opType,
    payload: payload ?? this.payload,
    baseVersion: baseVersion.present ? baseVersion.value : this.baseVersion,
    status: status ?? this.status,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    databaseName: databaseName ?? this.databaseName,
  );
  SyncOutboxEntry copyWithCompanion(SyncOutboxEntriesCompanion data) {
    return SyncOutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      resourceType: data.resourceType.present
          ? data.resourceType.value
          : this.resourceType,
      localId: data.localId.present ? data.localId.value : this.localId,
      opType: data.opType.present ? data.opType.value : this.opType,
      payload: data.payload.present ? data.payload.value : this.payload,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      status: data.status.present ? data.status.value : this.status,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      databaseName: data.databaseName.present
          ? data.databaseName.value
          : this.databaseName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxEntry(')
          ..write('id: $id, ')
          ..write('resourceType: $resourceType, ')
          ..write('localId: $localId, ')
          ..write('opType: $opType, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('databaseName: $databaseName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    resourceType,
    localId,
    opType,
    payload,
    baseVersion,
    status,
    lastError,
    createdAt,
    databaseName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxEntry &&
          other.id == this.id &&
          other.resourceType == this.resourceType &&
          other.localId == this.localId &&
          other.opType == this.opType &&
          other.payload == this.payload &&
          other.baseVersion == this.baseVersion &&
          other.status == this.status &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.databaseName == this.databaseName);
}

class SyncOutboxEntriesCompanion extends UpdateCompanion<SyncOutboxEntry> {
  final Value<int> id;
  final Value<String> resourceType;
  final Value<int> localId;
  final Value<String> opType;
  final Value<String> payload;
  final Value<int?> baseVersion;
  final Value<String> status;
  final Value<String?> lastError;
  final Value<String> createdAt;
  final Value<String> databaseName;
  const SyncOutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.resourceType = const Value.absent(),
    this.localId = const Value.absent(),
    this.opType = const Value.absent(),
    this.payload = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.databaseName = const Value.absent(),
  });
  SyncOutboxEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String resourceType,
    required int localId,
    required String opType,
    required String payload,
    this.baseVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    required String createdAt,
    this.databaseName = const Value.absent(),
  }) : resourceType = Value(resourceType),
       localId = Value(localId),
       opType = Value(opType),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? resourceType,
    Expression<int>? localId,
    Expression<String>? opType,
    Expression<String>? payload,
    Expression<int>? baseVersion,
    Expression<String>? status,
    Expression<String>? lastError,
    Expression<String>? createdAt,
    Expression<String>? databaseName,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resourceType != null) 'resource_type': resourceType,
      if (localId != null) 'local_id': localId,
      if (opType != null) 'op_type': opType,
      if (payload != null) 'payload': payload,
      if (baseVersion != null) 'base_version': baseVersion,
      if (status != null) 'status': status,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (databaseName != null) 'database_name': databaseName,
    });
  }

  SyncOutboxEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? resourceType,
    Value<int>? localId,
    Value<String>? opType,
    Value<String>? payload,
    Value<int?>? baseVersion,
    Value<String>? status,
    Value<String?>? lastError,
    Value<String>? createdAt,
    Value<String>? databaseName,
  }) {
    return SyncOutboxEntriesCompanion(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      localId: localId ?? this.localId,
      opType: opType ?? this.opType,
      payload: payload ?? this.payload,
      baseVersion: baseVersion ?? this.baseVersion,
      status: status ?? this.status,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      databaseName: databaseName ?? this.databaseName,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (resourceType.present) {
      map['resource_type'] = Variable<String>(resourceType.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (opType.present) {
      map['op_type'] = Variable<String>(opType.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (databaseName.present) {
      map['database_name'] = Variable<String>(databaseName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('resourceType: $resourceType, ')
          ..write('localId: $localId, ')
          ..write('opType: $opType, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('databaseName: $databaseName')
          ..write(')'))
        .toString();
  }
}

class $SyncConflictsTable extends SyncConflicts
    with TableInfo<$SyncConflictsTable, SyncConflict> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncConflictsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _resourceTypeMeta = const VerificationMeta(
    'resourceType',
  );
  @override
  late final GeneratedColumn<String> resourceType = GeneratedColumn<String>(
    'resource_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPayloadMeta = const VerificationMeta(
    'localPayload',
  );
  @override
  late final GeneratedColumn<String> localPayload = GeneratedColumn<String>(
    'local_payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverPayloadMeta = const VerificationMeta(
    'serverPayload',
  );
  @override
  late final GeneratedColumn<String> serverPayload = GeneratedColumn<String>(
    'server_payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detectedAtMeta = const VerificationMeta(
    'detectedAt',
  );
  @override
  late final GeneratedColumn<String> detectedAt = GeneratedColumn<String>(
    'detected_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _databaseNameMeta = const VerificationMeta(
    'databaseName',
  );
  @override
  late final GeneratedColumn<String> databaseName = GeneratedColumn<String>(
    'database_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resourceType,
    localId,
    localPayload,
    serverPayload,
    serverVersion,
    detectedAt,
    databaseName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_conflicts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncConflict> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('resource_type')) {
      context.handle(
        _resourceTypeMeta,
        resourceType.isAcceptableOrUnknown(
          data['resource_type']!,
          _resourceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resourceTypeMeta);
    }
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('local_payload')) {
      context.handle(
        _localPayloadMeta,
        localPayload.isAcceptableOrUnknown(
          data['local_payload']!,
          _localPayloadMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localPayloadMeta);
    }
    if (data.containsKey('server_payload')) {
      context.handle(
        _serverPayloadMeta,
        serverPayload.isAcceptableOrUnknown(
          data['server_payload']!,
          _serverPayloadMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serverPayloadMeta);
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serverVersionMeta);
    }
    if (data.containsKey('detected_at')) {
      context.handle(
        _detectedAtMeta,
        detectedAt.isAcceptableOrUnknown(data['detected_at']!, _detectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_detectedAtMeta);
    }
    if (data.containsKey('database_name')) {
      context.handle(
        _databaseNameMeta,
        databaseName.isAcceptableOrUnknown(
          data['database_name']!,
          _databaseNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncConflict map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncConflict(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      resourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_type'],
      )!,
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      localPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_payload'],
      )!,
      serverPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_payload'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      )!,
      detectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detected_at'],
      )!,
      databaseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}database_name'],
      )!,
    );
  }

  @override
  $SyncConflictsTable createAlias(String alias) {
    return $SyncConflictsTable(attachedDatabase, alias);
  }
}

class SyncConflict extends DataClass implements Insertable<SyncConflict> {
  final int id;
  final String resourceType;
  final int localId;
  final String localPayload;
  final String serverPayload;
  final int serverVersion;
  final String detectedAt;
  final String databaseName;
  const SyncConflict({
    required this.id,
    required this.resourceType,
    required this.localId,
    required this.localPayload,
    required this.serverPayload,
    required this.serverVersion,
    required this.detectedAt,
    required this.databaseName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['resource_type'] = Variable<String>(resourceType);
    map['local_id'] = Variable<int>(localId);
    map['local_payload'] = Variable<String>(localPayload);
    map['server_payload'] = Variable<String>(serverPayload);
    map['server_version'] = Variable<int>(serverVersion);
    map['detected_at'] = Variable<String>(detectedAt);
    map['database_name'] = Variable<String>(databaseName);
    return map;
  }

  SyncConflictsCompanion toCompanion(bool nullToAbsent) {
    return SyncConflictsCompanion(
      id: Value(id),
      resourceType: Value(resourceType),
      localId: Value(localId),
      localPayload: Value(localPayload),
      serverPayload: Value(serverPayload),
      serverVersion: Value(serverVersion),
      detectedAt: Value(detectedAt),
      databaseName: Value(databaseName),
    );
  }

  factory SyncConflict.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncConflict(
      id: serializer.fromJson<int>(json['id']),
      resourceType: serializer.fromJson<String>(json['resourceType']),
      localId: serializer.fromJson<int>(json['localId']),
      localPayload: serializer.fromJson<String>(json['localPayload']),
      serverPayload: serializer.fromJson<String>(json['serverPayload']),
      serverVersion: serializer.fromJson<int>(json['serverVersion']),
      detectedAt: serializer.fromJson<String>(json['detectedAt']),
      databaseName: serializer.fromJson<String>(json['databaseName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'resourceType': serializer.toJson<String>(resourceType),
      'localId': serializer.toJson<int>(localId),
      'localPayload': serializer.toJson<String>(localPayload),
      'serverPayload': serializer.toJson<String>(serverPayload),
      'serverVersion': serializer.toJson<int>(serverVersion),
      'detectedAt': serializer.toJson<String>(detectedAt),
      'databaseName': serializer.toJson<String>(databaseName),
    };
  }

  SyncConflict copyWith({
    int? id,
    String? resourceType,
    int? localId,
    String? localPayload,
    String? serverPayload,
    int? serverVersion,
    String? detectedAt,
    String? databaseName,
  }) => SyncConflict(
    id: id ?? this.id,
    resourceType: resourceType ?? this.resourceType,
    localId: localId ?? this.localId,
    localPayload: localPayload ?? this.localPayload,
    serverPayload: serverPayload ?? this.serverPayload,
    serverVersion: serverVersion ?? this.serverVersion,
    detectedAt: detectedAt ?? this.detectedAt,
    databaseName: databaseName ?? this.databaseName,
  );
  SyncConflict copyWithCompanion(SyncConflictsCompanion data) {
    return SyncConflict(
      id: data.id.present ? data.id.value : this.id,
      resourceType: data.resourceType.present
          ? data.resourceType.value
          : this.resourceType,
      localId: data.localId.present ? data.localId.value : this.localId,
      localPayload: data.localPayload.present
          ? data.localPayload.value
          : this.localPayload,
      serverPayload: data.serverPayload.present
          ? data.serverPayload.value
          : this.serverPayload,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      detectedAt: data.detectedAt.present
          ? data.detectedAt.value
          : this.detectedAt,
      databaseName: data.databaseName.present
          ? data.databaseName.value
          : this.databaseName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflict(')
          ..write('id: $id, ')
          ..write('resourceType: $resourceType, ')
          ..write('localId: $localId, ')
          ..write('localPayload: $localPayload, ')
          ..write('serverPayload: $serverPayload, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('databaseName: $databaseName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    resourceType,
    localId,
    localPayload,
    serverPayload,
    serverVersion,
    detectedAt,
    databaseName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncConflict &&
          other.id == this.id &&
          other.resourceType == this.resourceType &&
          other.localId == this.localId &&
          other.localPayload == this.localPayload &&
          other.serverPayload == this.serverPayload &&
          other.serverVersion == this.serverVersion &&
          other.detectedAt == this.detectedAt &&
          other.databaseName == this.databaseName);
}

class SyncConflictsCompanion extends UpdateCompanion<SyncConflict> {
  final Value<int> id;
  final Value<String> resourceType;
  final Value<int> localId;
  final Value<String> localPayload;
  final Value<String> serverPayload;
  final Value<int> serverVersion;
  final Value<String> detectedAt;
  final Value<String> databaseName;
  const SyncConflictsCompanion({
    this.id = const Value.absent(),
    this.resourceType = const Value.absent(),
    this.localId = const Value.absent(),
    this.localPayload = const Value.absent(),
    this.serverPayload = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.databaseName = const Value.absent(),
  });
  SyncConflictsCompanion.insert({
    this.id = const Value.absent(),
    required String resourceType,
    required int localId,
    required String localPayload,
    required String serverPayload,
    required int serverVersion,
    required String detectedAt,
    this.databaseName = const Value.absent(),
  }) : resourceType = Value(resourceType),
       localId = Value(localId),
       localPayload = Value(localPayload),
       serverPayload = Value(serverPayload),
       serverVersion = Value(serverVersion),
       detectedAt = Value(detectedAt);
  static Insertable<SyncConflict> custom({
    Expression<int>? id,
    Expression<String>? resourceType,
    Expression<int>? localId,
    Expression<String>? localPayload,
    Expression<String>? serverPayload,
    Expression<int>? serverVersion,
    Expression<String>? detectedAt,
    Expression<String>? databaseName,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resourceType != null) 'resource_type': resourceType,
      if (localId != null) 'local_id': localId,
      if (localPayload != null) 'local_payload': localPayload,
      if (serverPayload != null) 'server_payload': serverPayload,
      if (serverVersion != null) 'server_version': serverVersion,
      if (detectedAt != null) 'detected_at': detectedAt,
      if (databaseName != null) 'database_name': databaseName,
    });
  }

  SyncConflictsCompanion copyWith({
    Value<int>? id,
    Value<String>? resourceType,
    Value<int>? localId,
    Value<String>? localPayload,
    Value<String>? serverPayload,
    Value<int>? serverVersion,
    Value<String>? detectedAt,
    Value<String>? databaseName,
  }) {
    return SyncConflictsCompanion(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      localId: localId ?? this.localId,
      localPayload: localPayload ?? this.localPayload,
      serverPayload: serverPayload ?? this.serverPayload,
      serverVersion: serverVersion ?? this.serverVersion,
      detectedAt: detectedAt ?? this.detectedAt,
      databaseName: databaseName ?? this.databaseName,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (resourceType.present) {
      map['resource_type'] = Variable<String>(resourceType.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (localPayload.present) {
      map['local_payload'] = Variable<String>(localPayload.value);
    }
    if (serverPayload.present) {
      map['server_payload'] = Variable<String>(serverPayload.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (detectedAt.present) {
      map['detected_at'] = Variable<String>(detectedAt.value);
    }
    if (databaseName.present) {
      map['database_name'] = Variable<String>(databaseName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflictsCompanion(')
          ..write('id: $id, ')
          ..write('resourceType: $resourceType, ')
          ..write('localId: $localId, ')
          ..write('localPayload: $localPayload, ')
          ..write('serverPayload: $serverPayload, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('databaseName: $databaseName')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalItemsTable localItems = $LocalItemsTable(this);
  late final $LocalPriceHistoryTable localPriceHistory =
      $LocalPriceHistoryTable(this);
  late final $LocalSaleHistoryTable localSaleHistory = $LocalSaleHistoryTable(
    this,
  );
  late final $LocalActivityLogTable localActivityLog = $LocalActivityLogTable(
    this,
  );
  late final $LocalExpensesTable localExpenses = $LocalExpensesTable(this);
  late final $LocalTemplatesTable localTemplates = $LocalTemplatesTable(this);
  late final $LocalSettingsTable localSettings = $LocalSettingsTable(this);
  late final $RemoteCacheTable remoteCache = $RemoteCacheTable(this);
  late final $SyncOutboxEntriesTable syncOutboxEntries =
      $SyncOutboxEntriesTable(this);
  late final $SyncConflictsTable syncConflicts = $SyncConflictsTable(this);
  late final ItemsLocalDao itemsLocalDao = ItemsLocalDao(this as AppDatabase);
  late final ItemHistoryLocalDao itemHistoryLocalDao = ItemHistoryLocalDao(
    this as AppDatabase,
  );
  late final SyncOutboxDao syncOutboxDao = SyncOutboxDao(this as AppDatabase);
  late final ExpensesLocalDao expensesLocalDao = ExpensesLocalDao(
    this as AppDatabase,
  );
  late final TemplatesLocalDao templatesLocalDao = TemplatesLocalDao(
    this as AppDatabase,
  );
  late final SettingsLocalDao settingsLocalDao = SettingsLocalDao(
    this as AppDatabase,
  );
  late final RemoteCacheDao remoteCacheDao = RemoteCacheDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localItems,
    localPriceHistory,
    localSaleHistory,
    localActivityLog,
    localExpenses,
    localTemplates,
    localSettings,
    remoteCache,
    syncOutboxEntries,
    syncConflicts,
  ];
}

typedef $$LocalItemsTableCreateCompanionBuilder =
    LocalItemsCompanion Function({
      Value<int> localId,
      Value<int?> serverId,
      required String databaseName,
      Value<int> version,
      Value<String> syncStatus,
      required String name,
      Value<String> primaryStatus,
      Value<String> subStatus,
      Value<String> listedOn,
      Value<String> soldOn,
      Value<String> buyerName,
      Value<double> costPrice,
      Value<double> salePrice,
      Value<double> fees,
      Value<double> shippingCost,
      Value<String> shippingMethod,
      Value<bool> packed,
      Value<bool> hasPhotos,
      Value<String> trackingRef,
      Value<String> returnTrackingRef,
      Value<String> returnShippingMethod,
      Value<double> returnShippingCost,
      Value<String> source,
      Value<String> statusDate,
      Value<String> paidDate,
      Value<String> pendingPaymentDate,
      Value<String> reducedAt,
      Value<bool> reimbursed,
      Value<double> reimbursedAmount,
      Value<double> refundAmount,
      Value<String> listingTitle,
      Value<String> listingDescription,
      Value<bool> archived,
      Value<String> notes,
      Value<int> relistedCount,
      Value<String> deletedAt,
      required String createdAt,
      required String updatedAt,
    });
typedef $$LocalItemsTableUpdateCompanionBuilder =
    LocalItemsCompanion Function({
      Value<int> localId,
      Value<int?> serverId,
      Value<String> databaseName,
      Value<int> version,
      Value<String> syncStatus,
      Value<String> name,
      Value<String> primaryStatus,
      Value<String> subStatus,
      Value<String> listedOn,
      Value<String> soldOn,
      Value<String> buyerName,
      Value<double> costPrice,
      Value<double> salePrice,
      Value<double> fees,
      Value<double> shippingCost,
      Value<String> shippingMethod,
      Value<bool> packed,
      Value<bool> hasPhotos,
      Value<String> trackingRef,
      Value<String> returnTrackingRef,
      Value<String> returnShippingMethod,
      Value<double> returnShippingCost,
      Value<String> source,
      Value<String> statusDate,
      Value<String> paidDate,
      Value<String> pendingPaymentDate,
      Value<String> reducedAt,
      Value<bool> reimbursed,
      Value<double> reimbursedAmount,
      Value<double> refundAmount,
      Value<String> listingTitle,
      Value<String> listingDescription,
      Value<bool> archived,
      Value<String> notes,
      Value<int> relistedCount,
      Value<String> deletedAt,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

class $$LocalItemsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalItemsTable> {
  $$LocalItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryStatus => $composableBuilder(
    column: $table.primaryStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subStatus => $composableBuilder(
    column: $table.subStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listedOn => $composableBuilder(
    column: $table.listedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get soldOn => $composableBuilder(
    column: $table.soldOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buyerName => $composableBuilder(
    column: $table.buyerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get salePrice => $composableBuilder(
    column: $table.salePrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fees => $composableBuilder(
    column: $table.fees,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get shippingCost => $composableBuilder(
    column: $table.shippingCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shippingMethod => $composableBuilder(
    column: $table.shippingMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get packed => $composableBuilder(
    column: $table.packed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPhotos => $composableBuilder(
    column: $table.hasPhotos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackingRef => $composableBuilder(
    column: $table.trackingRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get returnTrackingRef => $composableBuilder(
    column: $table.returnTrackingRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get returnShippingMethod => $composableBuilder(
    column: $table.returnShippingMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get returnShippingCost => $composableBuilder(
    column: $table.returnShippingCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusDate => $composableBuilder(
    column: $table.statusDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paidDate => $composableBuilder(
    column: $table.paidDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendingPaymentDate => $composableBuilder(
    column: $table.pendingPaymentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reducedAt => $composableBuilder(
    column: $table.reducedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reimbursed => $composableBuilder(
    column: $table.reimbursed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get reimbursedAmount => $composableBuilder(
    column: $table.reimbursedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get refundAmount => $composableBuilder(
    column: $table.refundAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listingTitle => $composableBuilder(
    column: $table.listingTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listingDescription => $composableBuilder(
    column: $table.listingDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get relistedCount => $composableBuilder(
    column: $table.relistedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalItemsTable> {
  $$LocalItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryStatus => $composableBuilder(
    column: $table.primaryStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subStatus => $composableBuilder(
    column: $table.subStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listedOn => $composableBuilder(
    column: $table.listedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get soldOn => $composableBuilder(
    column: $table.soldOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buyerName => $composableBuilder(
    column: $table.buyerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get salePrice => $composableBuilder(
    column: $table.salePrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fees => $composableBuilder(
    column: $table.fees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get shippingCost => $composableBuilder(
    column: $table.shippingCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shippingMethod => $composableBuilder(
    column: $table.shippingMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get packed => $composableBuilder(
    column: $table.packed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPhotos => $composableBuilder(
    column: $table.hasPhotos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingRef => $composableBuilder(
    column: $table.trackingRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get returnTrackingRef => $composableBuilder(
    column: $table.returnTrackingRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get returnShippingMethod => $composableBuilder(
    column: $table.returnShippingMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get returnShippingCost => $composableBuilder(
    column: $table.returnShippingCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusDate => $composableBuilder(
    column: $table.statusDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paidDate => $composableBuilder(
    column: $table.paidDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendingPaymentDate => $composableBuilder(
    column: $table.pendingPaymentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reducedAt => $composableBuilder(
    column: $table.reducedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reimbursed => $composableBuilder(
    column: $table.reimbursed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get reimbursedAmount => $composableBuilder(
    column: $table.reimbursedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get refundAmount => $composableBuilder(
    column: $table.refundAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listingTitle => $composableBuilder(
    column: $table.listingTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listingDescription => $composableBuilder(
    column: $table.listingDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get relistedCount => $composableBuilder(
    column: $table.relistedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalItemsTable> {
  $$LocalItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get primaryStatus => $composableBuilder(
    column: $table.primaryStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subStatus =>
      $composableBuilder(column: $table.subStatus, builder: (column) => column);

  GeneratedColumn<String> get listedOn =>
      $composableBuilder(column: $table.listedOn, builder: (column) => column);

  GeneratedColumn<String> get soldOn =>
      $composableBuilder(column: $table.soldOn, builder: (column) => column);

  GeneratedColumn<String> get buyerName =>
      $composableBuilder(column: $table.buyerName, builder: (column) => column);

  GeneratedColumn<double> get costPrice =>
      $composableBuilder(column: $table.costPrice, builder: (column) => column);

  GeneratedColumn<double> get salePrice =>
      $composableBuilder(column: $table.salePrice, builder: (column) => column);

  GeneratedColumn<double> get fees =>
      $composableBuilder(column: $table.fees, builder: (column) => column);

  GeneratedColumn<double> get shippingCost => $composableBuilder(
    column: $table.shippingCost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shippingMethod => $composableBuilder(
    column: $table.shippingMethod,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get packed =>
      $composableBuilder(column: $table.packed, builder: (column) => column);

  GeneratedColumn<bool> get hasPhotos =>
      $composableBuilder(column: $table.hasPhotos, builder: (column) => column);

  GeneratedColumn<String> get trackingRef => $composableBuilder(
    column: $table.trackingRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get returnTrackingRef => $composableBuilder(
    column: $table.returnTrackingRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get returnShippingMethod => $composableBuilder(
    column: $table.returnShippingMethod,
    builder: (column) => column,
  );

  GeneratedColumn<double> get returnShippingCost => $composableBuilder(
    column: $table.returnShippingCost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get statusDate => $composableBuilder(
    column: $table.statusDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paidDate =>
      $composableBuilder(column: $table.paidDate, builder: (column) => column);

  GeneratedColumn<String> get pendingPaymentDate => $composableBuilder(
    column: $table.pendingPaymentDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reducedAt =>
      $composableBuilder(column: $table.reducedAt, builder: (column) => column);

  GeneratedColumn<bool> get reimbursed => $composableBuilder(
    column: $table.reimbursed,
    builder: (column) => column,
  );

  GeneratedColumn<double> get reimbursedAmount => $composableBuilder(
    column: $table.reimbursedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get refundAmount => $composableBuilder(
    column: $table.refundAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get listingTitle => $composableBuilder(
    column: $table.listingTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get listingDescription => $composableBuilder(
    column: $table.listingDescription,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get relistedCount => $composableBuilder(
    column: $table.relistedCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalItemsTable,
          LocalItem,
          $$LocalItemsTableFilterComposer,
          $$LocalItemsTableOrderingComposer,
          $$LocalItemsTableAnnotationComposer,
          $$LocalItemsTableCreateCompanionBuilder,
          $$LocalItemsTableUpdateCompanionBuilder,
          (
            LocalItem,
            BaseReferences<_$AppDatabase, $LocalItemsTable, LocalItem>,
          ),
          LocalItem,
          PrefetchHooks Function()
        > {
  $$LocalItemsTableTableManager(_$AppDatabase db, $LocalItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String> databaseName = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> primaryStatus = const Value.absent(),
                Value<String> subStatus = const Value.absent(),
                Value<String> listedOn = const Value.absent(),
                Value<String> soldOn = const Value.absent(),
                Value<String> buyerName = const Value.absent(),
                Value<double> costPrice = const Value.absent(),
                Value<double> salePrice = const Value.absent(),
                Value<double> fees = const Value.absent(),
                Value<double> shippingCost = const Value.absent(),
                Value<String> shippingMethod = const Value.absent(),
                Value<bool> packed = const Value.absent(),
                Value<bool> hasPhotos = const Value.absent(),
                Value<String> trackingRef = const Value.absent(),
                Value<String> returnTrackingRef = const Value.absent(),
                Value<String> returnShippingMethod = const Value.absent(),
                Value<double> returnShippingCost = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> statusDate = const Value.absent(),
                Value<String> paidDate = const Value.absent(),
                Value<String> pendingPaymentDate = const Value.absent(),
                Value<String> reducedAt = const Value.absent(),
                Value<bool> reimbursed = const Value.absent(),
                Value<double> reimbursedAmount = const Value.absent(),
                Value<double> refundAmount = const Value.absent(),
                Value<String> listingTitle = const Value.absent(),
                Value<String> listingDescription = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> relistedCount = const Value.absent(),
                Value<String> deletedAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => LocalItemsCompanion(
                localId: localId,
                serverId: serverId,
                databaseName: databaseName,
                version: version,
                syncStatus: syncStatus,
                name: name,
                primaryStatus: primaryStatus,
                subStatus: subStatus,
                listedOn: listedOn,
                soldOn: soldOn,
                buyerName: buyerName,
                costPrice: costPrice,
                salePrice: salePrice,
                fees: fees,
                shippingCost: shippingCost,
                shippingMethod: shippingMethod,
                packed: packed,
                hasPhotos: hasPhotos,
                trackingRef: trackingRef,
                returnTrackingRef: returnTrackingRef,
                returnShippingMethod: returnShippingMethod,
                returnShippingCost: returnShippingCost,
                source: source,
                statusDate: statusDate,
                paidDate: paidDate,
                pendingPaymentDate: pendingPaymentDate,
                reducedAt: reducedAt,
                reimbursed: reimbursed,
                reimbursedAmount: reimbursedAmount,
                refundAmount: refundAmount,
                listingTitle: listingTitle,
                listingDescription: listingDescription,
                archived: archived,
                notes: notes,
                relistedCount: relistedCount,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                required String databaseName,
                Value<int> version = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                required String name,
                Value<String> primaryStatus = const Value.absent(),
                Value<String> subStatus = const Value.absent(),
                Value<String> listedOn = const Value.absent(),
                Value<String> soldOn = const Value.absent(),
                Value<String> buyerName = const Value.absent(),
                Value<double> costPrice = const Value.absent(),
                Value<double> salePrice = const Value.absent(),
                Value<double> fees = const Value.absent(),
                Value<double> shippingCost = const Value.absent(),
                Value<String> shippingMethod = const Value.absent(),
                Value<bool> packed = const Value.absent(),
                Value<bool> hasPhotos = const Value.absent(),
                Value<String> trackingRef = const Value.absent(),
                Value<String> returnTrackingRef = const Value.absent(),
                Value<String> returnShippingMethod = const Value.absent(),
                Value<double> returnShippingCost = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> statusDate = const Value.absent(),
                Value<String> paidDate = const Value.absent(),
                Value<String> pendingPaymentDate = const Value.absent(),
                Value<String> reducedAt = const Value.absent(),
                Value<bool> reimbursed = const Value.absent(),
                Value<double> reimbursedAmount = const Value.absent(),
                Value<double> refundAmount = const Value.absent(),
                Value<String> listingTitle = const Value.absent(),
                Value<String> listingDescription = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> relistedCount = const Value.absent(),
                Value<String> deletedAt = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => LocalItemsCompanion.insert(
                localId: localId,
                serverId: serverId,
                databaseName: databaseName,
                version: version,
                syncStatus: syncStatus,
                name: name,
                primaryStatus: primaryStatus,
                subStatus: subStatus,
                listedOn: listedOn,
                soldOn: soldOn,
                buyerName: buyerName,
                costPrice: costPrice,
                salePrice: salePrice,
                fees: fees,
                shippingCost: shippingCost,
                shippingMethod: shippingMethod,
                packed: packed,
                hasPhotos: hasPhotos,
                trackingRef: trackingRef,
                returnTrackingRef: returnTrackingRef,
                returnShippingMethod: returnShippingMethod,
                returnShippingCost: returnShippingCost,
                source: source,
                statusDate: statusDate,
                paidDate: paidDate,
                pendingPaymentDate: pendingPaymentDate,
                reducedAt: reducedAt,
                reimbursed: reimbursed,
                reimbursedAmount: reimbursedAmount,
                refundAmount: refundAmount,
                listingTitle: listingTitle,
                listingDescription: listingDescription,
                archived: archived,
                notes: notes,
                relistedCount: relistedCount,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalItemsTable,
      LocalItem,
      $$LocalItemsTableFilterComposer,
      $$LocalItemsTableOrderingComposer,
      $$LocalItemsTableAnnotationComposer,
      $$LocalItemsTableCreateCompanionBuilder,
      $$LocalItemsTableUpdateCompanionBuilder,
      (LocalItem, BaseReferences<_$AppDatabase, $LocalItemsTable, LocalItem>),
      LocalItem,
      PrefetchHooks Function()
    >;
typedef $$LocalPriceHistoryTableCreateCompanionBuilder =
    LocalPriceHistoryCompanion Function({
      Value<int> id,
      required int itemLocalId,
      required double price,
      required String recordedAt,
    });
typedef $$LocalPriceHistoryTableUpdateCompanionBuilder =
    LocalPriceHistoryCompanion Function({
      Value<int> id,
      Value<int> itemLocalId,
      Value<double> price,
      Value<String> recordedAt,
    });

class $$LocalPriceHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $LocalPriceHistoryTable> {
  $$LocalPriceHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemLocalId => $composableBuilder(
    column: $table.itemLocalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalPriceHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalPriceHistoryTable> {
  $$LocalPriceHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemLocalId => $composableBuilder(
    column: $table.itemLocalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalPriceHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalPriceHistoryTable> {
  $$LocalPriceHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get itemLocalId => $composableBuilder(
    column: $table.itemLocalId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );
}

class $$LocalPriceHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalPriceHistoryTable,
          LocalPriceHistoryData,
          $$LocalPriceHistoryTableFilterComposer,
          $$LocalPriceHistoryTableOrderingComposer,
          $$LocalPriceHistoryTableAnnotationComposer,
          $$LocalPriceHistoryTableCreateCompanionBuilder,
          $$LocalPriceHistoryTableUpdateCompanionBuilder,
          (
            LocalPriceHistoryData,
            BaseReferences<
              _$AppDatabase,
              $LocalPriceHistoryTable,
              LocalPriceHistoryData
            >,
          ),
          LocalPriceHistoryData,
          PrefetchHooks Function()
        > {
  $$LocalPriceHistoryTableTableManager(
    _$AppDatabase db,
    $LocalPriceHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPriceHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPriceHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalPriceHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> itemLocalId = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<String> recordedAt = const Value.absent(),
              }) => LocalPriceHistoryCompanion(
                id: id,
                itemLocalId: itemLocalId,
                price: price,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int itemLocalId,
                required double price,
                required String recordedAt,
              }) => LocalPriceHistoryCompanion.insert(
                id: id,
                itemLocalId: itemLocalId,
                price: price,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalPriceHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalPriceHistoryTable,
      LocalPriceHistoryData,
      $$LocalPriceHistoryTableFilterComposer,
      $$LocalPriceHistoryTableOrderingComposer,
      $$LocalPriceHistoryTableAnnotationComposer,
      $$LocalPriceHistoryTableCreateCompanionBuilder,
      $$LocalPriceHistoryTableUpdateCompanionBuilder,
      (
        LocalPriceHistoryData,
        BaseReferences<
          _$AppDatabase,
          $LocalPriceHistoryTable,
          LocalPriceHistoryData
        >,
      ),
      LocalPriceHistoryData,
      PrefetchHooks Function()
    >;
typedef $$LocalSaleHistoryTableCreateCompanionBuilder =
    LocalSaleHistoryCompanion Function({
      Value<int> id,
      required int itemLocalId,
      Value<String> soldOn,
      Value<String> buyerName,
      Value<double> salePrice,
      Value<double> fees,
      Value<double> shippingCost,
      Value<String> shippingMethod,
      Value<String> trackingRef,
      Value<String> paidDate,
      Value<double> refundAmount,
      Value<bool> reimbursed,
      Value<double> reimbursedAmount,
      Value<double> returnShippingCost,
      Value<String> endedStatus,
      required String endedAt,
    });
typedef $$LocalSaleHistoryTableUpdateCompanionBuilder =
    LocalSaleHistoryCompanion Function({
      Value<int> id,
      Value<int> itemLocalId,
      Value<String> soldOn,
      Value<String> buyerName,
      Value<double> salePrice,
      Value<double> fees,
      Value<double> shippingCost,
      Value<String> shippingMethod,
      Value<String> trackingRef,
      Value<String> paidDate,
      Value<double> refundAmount,
      Value<bool> reimbursed,
      Value<double> reimbursedAmount,
      Value<double> returnShippingCost,
      Value<String> endedStatus,
      Value<String> endedAt,
    });

class $$LocalSaleHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSaleHistoryTable> {
  $$LocalSaleHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemLocalId => $composableBuilder(
    column: $table.itemLocalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get soldOn => $composableBuilder(
    column: $table.soldOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buyerName => $composableBuilder(
    column: $table.buyerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get salePrice => $composableBuilder(
    column: $table.salePrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fees => $composableBuilder(
    column: $table.fees,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get shippingCost => $composableBuilder(
    column: $table.shippingCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shippingMethod => $composableBuilder(
    column: $table.shippingMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackingRef => $composableBuilder(
    column: $table.trackingRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paidDate => $composableBuilder(
    column: $table.paidDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get refundAmount => $composableBuilder(
    column: $table.refundAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reimbursed => $composableBuilder(
    column: $table.reimbursed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get reimbursedAmount => $composableBuilder(
    column: $table.reimbursedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get returnShippingCost => $composableBuilder(
    column: $table.returnShippingCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endedStatus => $composableBuilder(
    column: $table.endedStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSaleHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSaleHistoryTable> {
  $$LocalSaleHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemLocalId => $composableBuilder(
    column: $table.itemLocalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get soldOn => $composableBuilder(
    column: $table.soldOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buyerName => $composableBuilder(
    column: $table.buyerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get salePrice => $composableBuilder(
    column: $table.salePrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fees => $composableBuilder(
    column: $table.fees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get shippingCost => $composableBuilder(
    column: $table.shippingCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shippingMethod => $composableBuilder(
    column: $table.shippingMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingRef => $composableBuilder(
    column: $table.trackingRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paidDate => $composableBuilder(
    column: $table.paidDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get refundAmount => $composableBuilder(
    column: $table.refundAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reimbursed => $composableBuilder(
    column: $table.reimbursed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get reimbursedAmount => $composableBuilder(
    column: $table.reimbursedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get returnShippingCost => $composableBuilder(
    column: $table.returnShippingCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedStatus => $composableBuilder(
    column: $table.endedStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSaleHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSaleHistoryTable> {
  $$LocalSaleHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get itemLocalId => $composableBuilder(
    column: $table.itemLocalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get soldOn =>
      $composableBuilder(column: $table.soldOn, builder: (column) => column);

  GeneratedColumn<String> get buyerName =>
      $composableBuilder(column: $table.buyerName, builder: (column) => column);

  GeneratedColumn<double> get salePrice =>
      $composableBuilder(column: $table.salePrice, builder: (column) => column);

  GeneratedColumn<double> get fees =>
      $composableBuilder(column: $table.fees, builder: (column) => column);

  GeneratedColumn<double> get shippingCost => $composableBuilder(
    column: $table.shippingCost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shippingMethod => $composableBuilder(
    column: $table.shippingMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackingRef => $composableBuilder(
    column: $table.trackingRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paidDate =>
      $composableBuilder(column: $table.paidDate, builder: (column) => column);

  GeneratedColumn<double> get refundAmount => $composableBuilder(
    column: $table.refundAmount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reimbursed => $composableBuilder(
    column: $table.reimbursed,
    builder: (column) => column,
  );

  GeneratedColumn<double> get reimbursedAmount => $composableBuilder(
    column: $table.reimbursedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get returnShippingCost => $composableBuilder(
    column: $table.returnShippingCost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endedStatus => $composableBuilder(
    column: $table.endedStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);
}

class $$LocalSaleHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSaleHistoryTable,
          LocalSaleHistoryData,
          $$LocalSaleHistoryTableFilterComposer,
          $$LocalSaleHistoryTableOrderingComposer,
          $$LocalSaleHistoryTableAnnotationComposer,
          $$LocalSaleHistoryTableCreateCompanionBuilder,
          $$LocalSaleHistoryTableUpdateCompanionBuilder,
          (
            LocalSaleHistoryData,
            BaseReferences<
              _$AppDatabase,
              $LocalSaleHistoryTable,
              LocalSaleHistoryData
            >,
          ),
          LocalSaleHistoryData,
          PrefetchHooks Function()
        > {
  $$LocalSaleHistoryTableTableManager(
    _$AppDatabase db,
    $LocalSaleHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSaleHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSaleHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSaleHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> itemLocalId = const Value.absent(),
                Value<String> soldOn = const Value.absent(),
                Value<String> buyerName = const Value.absent(),
                Value<double> salePrice = const Value.absent(),
                Value<double> fees = const Value.absent(),
                Value<double> shippingCost = const Value.absent(),
                Value<String> shippingMethod = const Value.absent(),
                Value<String> trackingRef = const Value.absent(),
                Value<String> paidDate = const Value.absent(),
                Value<double> refundAmount = const Value.absent(),
                Value<bool> reimbursed = const Value.absent(),
                Value<double> reimbursedAmount = const Value.absent(),
                Value<double> returnShippingCost = const Value.absent(),
                Value<String> endedStatus = const Value.absent(),
                Value<String> endedAt = const Value.absent(),
              }) => LocalSaleHistoryCompanion(
                id: id,
                itemLocalId: itemLocalId,
                soldOn: soldOn,
                buyerName: buyerName,
                salePrice: salePrice,
                fees: fees,
                shippingCost: shippingCost,
                shippingMethod: shippingMethod,
                trackingRef: trackingRef,
                paidDate: paidDate,
                refundAmount: refundAmount,
                reimbursed: reimbursed,
                reimbursedAmount: reimbursedAmount,
                returnShippingCost: returnShippingCost,
                endedStatus: endedStatus,
                endedAt: endedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int itemLocalId,
                Value<String> soldOn = const Value.absent(),
                Value<String> buyerName = const Value.absent(),
                Value<double> salePrice = const Value.absent(),
                Value<double> fees = const Value.absent(),
                Value<double> shippingCost = const Value.absent(),
                Value<String> shippingMethod = const Value.absent(),
                Value<String> trackingRef = const Value.absent(),
                Value<String> paidDate = const Value.absent(),
                Value<double> refundAmount = const Value.absent(),
                Value<bool> reimbursed = const Value.absent(),
                Value<double> reimbursedAmount = const Value.absent(),
                Value<double> returnShippingCost = const Value.absent(),
                Value<String> endedStatus = const Value.absent(),
                required String endedAt,
              }) => LocalSaleHistoryCompanion.insert(
                id: id,
                itemLocalId: itemLocalId,
                soldOn: soldOn,
                buyerName: buyerName,
                salePrice: salePrice,
                fees: fees,
                shippingCost: shippingCost,
                shippingMethod: shippingMethod,
                trackingRef: trackingRef,
                paidDate: paidDate,
                refundAmount: refundAmount,
                reimbursed: reimbursed,
                reimbursedAmount: reimbursedAmount,
                returnShippingCost: returnShippingCost,
                endedStatus: endedStatus,
                endedAt: endedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSaleHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSaleHistoryTable,
      LocalSaleHistoryData,
      $$LocalSaleHistoryTableFilterComposer,
      $$LocalSaleHistoryTableOrderingComposer,
      $$LocalSaleHistoryTableAnnotationComposer,
      $$LocalSaleHistoryTableCreateCompanionBuilder,
      $$LocalSaleHistoryTableUpdateCompanionBuilder,
      (
        LocalSaleHistoryData,
        BaseReferences<
          _$AppDatabase,
          $LocalSaleHistoryTable,
          LocalSaleHistoryData
        >,
      ),
      LocalSaleHistoryData,
      PrefetchHooks Function()
    >;
typedef $$LocalActivityLogTableCreateCompanionBuilder =
    LocalActivityLogCompanion Function({
      Value<int> id,
      required int itemLocalId,
      required String note,
      required String createdAt,
    });
typedef $$LocalActivityLogTableUpdateCompanionBuilder =
    LocalActivityLogCompanion Function({
      Value<int> id,
      Value<int> itemLocalId,
      Value<String> note,
      Value<String> createdAt,
    });

class $$LocalActivityLogTableFilterComposer
    extends Composer<_$AppDatabase, $LocalActivityLogTable> {
  $$LocalActivityLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemLocalId => $composableBuilder(
    column: $table.itemLocalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalActivityLogTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalActivityLogTable> {
  $$LocalActivityLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemLocalId => $composableBuilder(
    column: $table.itemLocalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalActivityLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalActivityLogTable> {
  $$LocalActivityLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get itemLocalId => $composableBuilder(
    column: $table.itemLocalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalActivityLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalActivityLogTable,
          LocalActivityLogData,
          $$LocalActivityLogTableFilterComposer,
          $$LocalActivityLogTableOrderingComposer,
          $$LocalActivityLogTableAnnotationComposer,
          $$LocalActivityLogTableCreateCompanionBuilder,
          $$LocalActivityLogTableUpdateCompanionBuilder,
          (
            LocalActivityLogData,
            BaseReferences<
              _$AppDatabase,
              $LocalActivityLogTable,
              LocalActivityLogData
            >,
          ),
          LocalActivityLogData,
          PrefetchHooks Function()
        > {
  $$LocalActivityLogTableTableManager(
    _$AppDatabase db,
    $LocalActivityLogTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalActivityLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalActivityLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalActivityLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> itemLocalId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => LocalActivityLogCompanion(
                id: id,
                itemLocalId: itemLocalId,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int itemLocalId,
                required String note,
                required String createdAt,
              }) => LocalActivityLogCompanion.insert(
                id: id,
                itemLocalId: itemLocalId,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalActivityLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalActivityLogTable,
      LocalActivityLogData,
      $$LocalActivityLogTableFilterComposer,
      $$LocalActivityLogTableOrderingComposer,
      $$LocalActivityLogTableAnnotationComposer,
      $$LocalActivityLogTableCreateCompanionBuilder,
      $$LocalActivityLogTableUpdateCompanionBuilder,
      (
        LocalActivityLogData,
        BaseReferences<
          _$AppDatabase,
          $LocalActivityLogTable,
          LocalActivityLogData
        >,
      ),
      LocalActivityLogData,
      PrefetchHooks Function()
    >;
typedef $$LocalExpensesTableCreateCompanionBuilder =
    LocalExpensesCompanion Function({
      Value<int> localId,
      Value<int?> serverId,
      required String databaseName,
      Value<int> version,
      Value<String> syncStatus,
      Value<String> description,
      Value<String> category,
      Value<double> amount,
      Value<String> expenseDate,
      Value<String> notes,
      Value<String> deletedAt,
      required String createdAt,
      required String updatedAt,
    });
typedef $$LocalExpensesTableUpdateCompanionBuilder =
    LocalExpensesCompanion Function({
      Value<int> localId,
      Value<int?> serverId,
      Value<String> databaseName,
      Value<int> version,
      Value<String> syncStatus,
      Value<String> description,
      Value<String> category,
      Value<double> amount,
      Value<String> expenseDate,
      Value<String> notes,
      Value<String> deletedAt,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

class $$LocalExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalExpensesTable> {
  $$LocalExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expenseDate => $composableBuilder(
    column: $table.expenseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalExpensesTable> {
  $$LocalExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expenseDate => $composableBuilder(
    column: $table.expenseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalExpensesTable> {
  $$LocalExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get expenseDate => $composableBuilder(
    column: $table.expenseDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalExpensesTable,
          LocalExpense,
          $$LocalExpensesTableFilterComposer,
          $$LocalExpensesTableOrderingComposer,
          $$LocalExpensesTableAnnotationComposer,
          $$LocalExpensesTableCreateCompanionBuilder,
          $$LocalExpensesTableUpdateCompanionBuilder,
          (
            LocalExpense,
            BaseReferences<_$AppDatabase, $LocalExpensesTable, LocalExpense>,
          ),
          LocalExpense,
          PrefetchHooks Function()
        > {
  $$LocalExpensesTableTableManager(_$AppDatabase db, $LocalExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String> databaseName = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> expenseDate = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> deletedAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => LocalExpensesCompanion(
                localId: localId,
                serverId: serverId,
                databaseName: databaseName,
                version: version,
                syncStatus: syncStatus,
                description: description,
                category: category,
                amount: amount,
                expenseDate: expenseDate,
                notes: notes,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                required String databaseName,
                Value<int> version = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> expenseDate = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> deletedAt = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => LocalExpensesCompanion.insert(
                localId: localId,
                serverId: serverId,
                databaseName: databaseName,
                version: version,
                syncStatus: syncStatus,
                description: description,
                category: category,
                amount: amount,
                expenseDate: expenseDate,
                notes: notes,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalExpensesTable,
      LocalExpense,
      $$LocalExpensesTableFilterComposer,
      $$LocalExpensesTableOrderingComposer,
      $$LocalExpensesTableAnnotationComposer,
      $$LocalExpensesTableCreateCompanionBuilder,
      $$LocalExpensesTableUpdateCompanionBuilder,
      (
        LocalExpense,
        BaseReferences<_$AppDatabase, $LocalExpensesTable, LocalExpense>,
      ),
      LocalExpense,
      PrefetchHooks Function()
    >;
typedef $$LocalTemplatesTableCreateCompanionBuilder =
    LocalTemplatesCompanion Function({
      Value<int> localId,
      Value<int?> serverId,
      required String databaseName,
      Value<int> version,
      Value<String> syncStatus,
      Value<String> category,
      Value<String> templateText,
      Value<String> deletedAt,
      required String createdAt,
    });
typedef $$LocalTemplatesTableUpdateCompanionBuilder =
    LocalTemplatesCompanion Function({
      Value<int> localId,
      Value<int?> serverId,
      Value<String> databaseName,
      Value<int> version,
      Value<String> syncStatus,
      Value<String> category,
      Value<String> templateText,
      Value<String> deletedAt,
      Value<String> createdAt,
    });

class $$LocalTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalTemplatesTable> {
  $$LocalTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateText => $composableBuilder(
    column: $table.templateText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalTemplatesTable> {
  $$LocalTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateText => $composableBuilder(
    column: $table.templateText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalTemplatesTable> {
  $$LocalTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get templateText => $composableBuilder(
    column: $table.templateText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalTemplatesTable,
          LocalTemplate,
          $$LocalTemplatesTableFilterComposer,
          $$LocalTemplatesTableOrderingComposer,
          $$LocalTemplatesTableAnnotationComposer,
          $$LocalTemplatesTableCreateCompanionBuilder,
          $$LocalTemplatesTableUpdateCompanionBuilder,
          (
            LocalTemplate,
            BaseReferences<_$AppDatabase, $LocalTemplatesTable, LocalTemplate>,
          ),
          LocalTemplate,
          PrefetchHooks Function()
        > {
  $$LocalTemplatesTableTableManager(
    _$AppDatabase db,
    $LocalTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String> databaseName = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> templateText = const Value.absent(),
                Value<String> deletedAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => LocalTemplatesCompanion(
                localId: localId,
                serverId: serverId,
                databaseName: databaseName,
                version: version,
                syncStatus: syncStatus,
                category: category,
                templateText: templateText,
                deletedAt: deletedAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                required String databaseName,
                Value<int> version = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> templateText = const Value.absent(),
                Value<String> deletedAt = const Value.absent(),
                required String createdAt,
              }) => LocalTemplatesCompanion.insert(
                localId: localId,
                serverId: serverId,
                databaseName: databaseName,
                version: version,
                syncStatus: syncStatus,
                category: category,
                templateText: templateText,
                deletedAt: deletedAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalTemplatesTable,
      LocalTemplate,
      $$LocalTemplatesTableFilterComposer,
      $$LocalTemplatesTableOrderingComposer,
      $$LocalTemplatesTableAnnotationComposer,
      $$LocalTemplatesTableCreateCompanionBuilder,
      $$LocalTemplatesTableUpdateCompanionBuilder,
      (
        LocalTemplate,
        BaseReferences<_$AppDatabase, $LocalTemplatesTable, LocalTemplate>,
      ),
      LocalTemplate,
      PrefetchHooks Function()
    >;
typedef $$LocalSettingsTableCreateCompanionBuilder =
    LocalSettingsCompanion Function({
      required String databaseName,
      Value<String> raw,
      Value<int> version,
      Value<String> syncStatus,
      Value<String> updatedAt,
      Value<int> rowid,
    });
typedef $$LocalSettingsTableUpdateCompanionBuilder =
    LocalSettingsCompanion Function({
      Value<String> databaseName,
      Value<String> raw,
      Value<int> version,
      Value<String> syncStatus,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$LocalSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get raw => $composableBuilder(
    column: $table.raw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get raw => $composableBuilder(
    column: $table.raw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get raw =>
      $composableBuilder(column: $table.raw, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSettingsTable,
          LocalSetting,
          $$LocalSettingsTableFilterComposer,
          $$LocalSettingsTableOrderingComposer,
          $$LocalSettingsTableAnnotationComposer,
          $$LocalSettingsTableCreateCompanionBuilder,
          $$LocalSettingsTableUpdateCompanionBuilder,
          (
            LocalSetting,
            BaseReferences<_$AppDatabase, $LocalSettingsTable, LocalSetting>,
          ),
          LocalSetting,
          PrefetchHooks Function()
        > {
  $$LocalSettingsTableTableManager(_$AppDatabase db, $LocalSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> databaseName = const Value.absent(),
                Value<String> raw = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSettingsCompanion(
                databaseName: databaseName,
                raw: raw,
                version: version,
                syncStatus: syncStatus,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String databaseName,
                Value<String> raw = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSettingsCompanion.insert(
                databaseName: databaseName,
                raw: raw,
                version: version,
                syncStatus: syncStatus,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSettingsTable,
      LocalSetting,
      $$LocalSettingsTableFilterComposer,
      $$LocalSettingsTableOrderingComposer,
      $$LocalSettingsTableAnnotationComposer,
      $$LocalSettingsTableCreateCompanionBuilder,
      $$LocalSettingsTableUpdateCompanionBuilder,
      (
        LocalSetting,
        BaseReferences<_$AppDatabase, $LocalSettingsTable, LocalSetting>,
      ),
      LocalSetting,
      PrefetchHooks Function()
    >;
typedef $$RemoteCacheTableCreateCompanionBuilder =
    RemoteCacheCompanion Function({
      required String databaseName,
      required String cacheKey,
      required String payload,
      required String fetchedAt,
      Value<int> rowid,
    });
typedef $$RemoteCacheTableUpdateCompanionBuilder =
    RemoteCacheCompanion Function({
      Value<String> databaseName,
      Value<String> cacheKey,
      Value<String> payload,
      Value<String> fetchedAt,
      Value<int> rowid,
    });

class $$RemoteCacheTableFilterComposer
    extends Composer<_$AppDatabase, $RemoteCacheTable> {
  $$RemoteCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemoteCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $RemoteCacheTable> {
  $$RemoteCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemoteCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemoteCacheTable> {
  $$RemoteCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$RemoteCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemoteCacheTable,
          RemoteCacheData,
          $$RemoteCacheTableFilterComposer,
          $$RemoteCacheTableOrderingComposer,
          $$RemoteCacheTableAnnotationComposer,
          $$RemoteCacheTableCreateCompanionBuilder,
          $$RemoteCacheTableUpdateCompanionBuilder,
          (
            RemoteCacheData,
            BaseReferences<_$AppDatabase, $RemoteCacheTable, RemoteCacheData>,
          ),
          RemoteCacheData,
          PrefetchHooks Function()
        > {
  $$RemoteCacheTableTableManager(_$AppDatabase db, $RemoteCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemoteCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemoteCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemoteCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> databaseName = const Value.absent(),
                Value<String> cacheKey = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemoteCacheCompanion(
                databaseName: databaseName,
                cacheKey: cacheKey,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String databaseName,
                required String cacheKey,
                required String payload,
                required String fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => RemoteCacheCompanion.insert(
                databaseName: databaseName,
                cacheKey: cacheKey,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemoteCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemoteCacheTable,
      RemoteCacheData,
      $$RemoteCacheTableFilterComposer,
      $$RemoteCacheTableOrderingComposer,
      $$RemoteCacheTableAnnotationComposer,
      $$RemoteCacheTableCreateCompanionBuilder,
      $$RemoteCacheTableUpdateCompanionBuilder,
      (
        RemoteCacheData,
        BaseReferences<_$AppDatabase, $RemoteCacheTable, RemoteCacheData>,
      ),
      RemoteCacheData,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxEntriesTableCreateCompanionBuilder =
    SyncOutboxEntriesCompanion Function({
      Value<int> id,
      required String resourceType,
      required int localId,
      required String opType,
      required String payload,
      Value<int?> baseVersion,
      Value<String> status,
      Value<String?> lastError,
      required String createdAt,
      Value<String> databaseName,
    });
typedef $$SyncOutboxEntriesTableUpdateCompanionBuilder =
    SyncOutboxEntriesCompanion Function({
      Value<int> id,
      Value<String> resourceType,
      Value<int> localId,
      Value<String> opType,
      Value<String> payload,
      Value<int?> baseVersion,
      Value<String> status,
      Value<String?> lastError,
      Value<String> createdAt,
      Value<String> databaseName,
    });

class $$SyncOutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxEntriesTable> {
  $$SyncOutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxEntriesTable> {
  $$SyncOutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxEntriesTable> {
  $$SyncOutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get opType =>
      $composableBuilder(column: $table.opType, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => column,
  );
}

class $$SyncOutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxEntriesTable,
          SyncOutboxEntry,
          $$SyncOutboxEntriesTableFilterComposer,
          $$SyncOutboxEntriesTableOrderingComposer,
          $$SyncOutboxEntriesTableAnnotationComposer,
          $$SyncOutboxEntriesTableCreateCompanionBuilder,
          $$SyncOutboxEntriesTableUpdateCompanionBuilder,
          (
            SyncOutboxEntry,
            BaseReferences<
              _$AppDatabase,
              $SyncOutboxEntriesTable,
              SyncOutboxEntry
            >,
          ),
          SyncOutboxEntry,
          PrefetchHooks Function()
        > {
  $$SyncOutboxEntriesTableTableManager(
    _$AppDatabase db,
    $SyncOutboxEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> resourceType = const Value.absent(),
                Value<int> localId = const Value.absent(),
                Value<String> opType = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int?> baseVersion = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> databaseName = const Value.absent(),
              }) => SyncOutboxEntriesCompanion(
                id: id,
                resourceType: resourceType,
                localId: localId,
                opType: opType,
                payload: payload,
                baseVersion: baseVersion,
                status: status,
                lastError: lastError,
                createdAt: createdAt,
                databaseName: databaseName,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String resourceType,
                required int localId,
                required String opType,
                required String payload,
                Value<int?> baseVersion = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required String createdAt,
                Value<String> databaseName = const Value.absent(),
              }) => SyncOutboxEntriesCompanion.insert(
                id: id,
                resourceType: resourceType,
                localId: localId,
                opType: opType,
                payload: payload,
                baseVersion: baseVersion,
                status: status,
                lastError: lastError,
                createdAt: createdAt,
                databaseName: databaseName,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxEntriesTable,
      SyncOutboxEntry,
      $$SyncOutboxEntriesTableFilterComposer,
      $$SyncOutboxEntriesTableOrderingComposer,
      $$SyncOutboxEntriesTableAnnotationComposer,
      $$SyncOutboxEntriesTableCreateCompanionBuilder,
      $$SyncOutboxEntriesTableUpdateCompanionBuilder,
      (
        SyncOutboxEntry,
        BaseReferences<_$AppDatabase, $SyncOutboxEntriesTable, SyncOutboxEntry>,
      ),
      SyncOutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$SyncConflictsTableCreateCompanionBuilder =
    SyncConflictsCompanion Function({
      Value<int> id,
      required String resourceType,
      required int localId,
      required String localPayload,
      required String serverPayload,
      required int serverVersion,
      required String detectedAt,
      Value<String> databaseName,
    });
typedef $$SyncConflictsTableUpdateCompanionBuilder =
    SyncConflictsCompanion Function({
      Value<int> id,
      Value<String> resourceType,
      Value<int> localId,
      Value<String> localPayload,
      Value<String> serverPayload,
      Value<int> serverVersion,
      Value<String> detectedAt,
      Value<String> databaseName,
    });

class $$SyncConflictsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPayload => $composableBuilder(
    column: $table.localPayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverPayload => $composableBuilder(
    column: $table.serverPayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncConflictsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPayload => $composableBuilder(
    column: $table.localPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverPayload => $composableBuilder(
    column: $table.serverPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncConflictsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get localPayload => $composableBuilder(
    column: $table.localPayload,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverPayload => $composableBuilder(
    column: $table.serverPayload,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get databaseName => $composableBuilder(
    column: $table.databaseName,
    builder: (column) => column,
  );
}

class $$SyncConflictsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncConflictsTable,
          SyncConflict,
          $$SyncConflictsTableFilterComposer,
          $$SyncConflictsTableOrderingComposer,
          $$SyncConflictsTableAnnotationComposer,
          $$SyncConflictsTableCreateCompanionBuilder,
          $$SyncConflictsTableUpdateCompanionBuilder,
          (
            SyncConflict,
            BaseReferences<_$AppDatabase, $SyncConflictsTable, SyncConflict>,
          ),
          SyncConflict,
          PrefetchHooks Function()
        > {
  $$SyncConflictsTableTableManager(_$AppDatabase db, $SyncConflictsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncConflictsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncConflictsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncConflictsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> resourceType = const Value.absent(),
                Value<int> localId = const Value.absent(),
                Value<String> localPayload = const Value.absent(),
                Value<String> serverPayload = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<String> detectedAt = const Value.absent(),
                Value<String> databaseName = const Value.absent(),
              }) => SyncConflictsCompanion(
                id: id,
                resourceType: resourceType,
                localId: localId,
                localPayload: localPayload,
                serverPayload: serverPayload,
                serverVersion: serverVersion,
                detectedAt: detectedAt,
                databaseName: databaseName,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String resourceType,
                required int localId,
                required String localPayload,
                required String serverPayload,
                required int serverVersion,
                required String detectedAt,
                Value<String> databaseName = const Value.absent(),
              }) => SyncConflictsCompanion.insert(
                id: id,
                resourceType: resourceType,
                localId: localId,
                localPayload: localPayload,
                serverPayload: serverPayload,
                serverVersion: serverVersion,
                detectedAt: detectedAt,
                databaseName: databaseName,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncConflictsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncConflictsTable,
      SyncConflict,
      $$SyncConflictsTableFilterComposer,
      $$SyncConflictsTableOrderingComposer,
      $$SyncConflictsTableAnnotationComposer,
      $$SyncConflictsTableCreateCompanionBuilder,
      $$SyncConflictsTableUpdateCompanionBuilder,
      (
        SyncConflict,
        BaseReferences<_$AppDatabase, $SyncConflictsTable, SyncConflict>,
      ),
      SyncConflict,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalItemsTableTableManager get localItems =>
      $$LocalItemsTableTableManager(_db, _db.localItems);
  $$LocalPriceHistoryTableTableManager get localPriceHistory =>
      $$LocalPriceHistoryTableTableManager(_db, _db.localPriceHistory);
  $$LocalSaleHistoryTableTableManager get localSaleHistory =>
      $$LocalSaleHistoryTableTableManager(_db, _db.localSaleHistory);
  $$LocalActivityLogTableTableManager get localActivityLog =>
      $$LocalActivityLogTableTableManager(_db, _db.localActivityLog);
  $$LocalExpensesTableTableManager get localExpenses =>
      $$LocalExpensesTableTableManager(_db, _db.localExpenses);
  $$LocalTemplatesTableTableManager get localTemplates =>
      $$LocalTemplatesTableTableManager(_db, _db.localTemplates);
  $$LocalSettingsTableTableManager get localSettings =>
      $$LocalSettingsTableTableManager(_db, _db.localSettings);
  $$RemoteCacheTableTableManager get remoteCache =>
      $$RemoteCacheTableTableManager(_db, _db.remoteCache);
  $$SyncOutboxEntriesTableTableManager get syncOutboxEntries =>
      $$SyncOutboxEntriesTableTableManager(_db, _db.syncOutboxEntries);
  $$SyncConflictsTableTableManager get syncConflicts =>
      $$SyncConflictsTableTableManager(_db, _db.syncConflicts);
}
