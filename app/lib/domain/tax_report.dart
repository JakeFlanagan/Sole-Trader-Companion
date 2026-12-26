/// Wraps `GET /tax`'s raw JSON (see API.md's Tax section) - same rationale
/// as [DashboardStats]: a large, read-only, server-computed report, never
/// edited by the client.
class TaxReport {
  const TaxReport({required this.raw, required this.fetchedAt});

  final Map<String, dynamic> raw;
  final DateTime fetchedAt;

  Map<String, dynamic> get totals => (raw['totals'] as Map?)?.cast<String, dynamic>() ?? const {};

  List<Map<String, dynamic>> _list(String key) =>
      ((raw[key] as List?) ?? const []).map((e) => (e as Map).cast<String, dynamic>()).toList();

  List<Map<String, dynamic>> get items => _list('items');
  List<Map<String, dynamic>> get expenses => _list('expenses');
  List<Map<String, dynamic>> get unaccounted => _list('unaccounted');
  List<Map<String, dynamic>> get quarterlyTrend => _list('quarterly_trend');
}
