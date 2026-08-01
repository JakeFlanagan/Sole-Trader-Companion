/// The per-database settings blob (`GET`/`PUT /settings`) - platform fees,
/// shipping rates, deadstock threshold, account type, etc. Deliberately
/// keeps the raw key/value map (`raw`) alongside typed accessors rather than
/// a fixed field list: the backend documents this as "every key, filling in
/// defaults for any missing one" (API.md), i.e. an open-ended bag of keys,
/// not a fixed row shape like Item/Expense/Template.
class AppSettings {
  const AppSettings({required this.raw, required this.version});

  final Map<String, dynamic> raw;
  final int version;

  String get currencySymbol => raw['currency_symbol'] as String? ?? '£';
  String get accountType => raw['account_type'] as String? ?? 'personal';
  bool get deadstockEnabled => raw['deadstock_enabled'] as bool? ?? true;
  int get deadstockDays => (raw['deadstock_days'] as num?)?.toInt() ?? 14;

  /// `{"Vinted": {"percent": 0, "fixed": 0, "note": "..."}, ...}`
  Map<String, Map<String, dynamic>> get platformFees {
    final fees = raw['platform_fees'] as Map? ?? {};
    return fees.map((k, v) => MapEntry(k as String, (v as Map).cast<String, dynamic>()));
  }

  /// `{"Royal Mail": {"Small": 3.5, ...}, ...}`
  Map<String, Map<String, double>> get shippingRates {
    final rates = raw['shipping_rates'] as Map? ?? {};
    return rates.map((carrier, sizes) => MapEntry(
          carrier as String,
          (sizes as Map).map((size, price) => MapEntry(size as String, (price as num).toDouble())),
        ));
  }

  List<Map<String, dynamic>> get priceCheckLinks {
    final links = raw['price_check_links'] as List? ?? [];
    return links.map((e) => (e as Map).cast<String, dynamic>()).toList();
  }

  AppSettings copyWithRaw(Map<String, dynamic> overrides) {
    return AppSettings(raw: {...raw, ...overrides}, version: version);
  }
}
