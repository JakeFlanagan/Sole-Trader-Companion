/// Wraps `GET /stats`'s raw JSON (see API.md's Dashboard section) rather
/// than a fully-typed model - the response is a large, server-computed grab
/// bag of totals and item lists that the Dashboard screen only ever reads,
/// never edits, so there's no round-trip-to-JSON need a typed model would
/// otherwise justify.
class DashboardStats {
  const DashboardStats({required this.raw, required this.fetchedAt});

  final Map<String, dynamic> raw;

  /// When this snapshot was fetched (local wall-clock time) - drives the
  /// Dashboard's "offline - last updated Xm ago" banner.
  final DateTime fetchedAt;

  num _num(String key) => (raw[key] as num?) ?? 0;

  int get totalItems => _num('total_items').toInt();
  double get paidTotal => _num('paid_total').toDouble();
  double get paidProfit => _num('paid_profit').toDouble();
  int get paidCount => _num('paid_count').toInt();
  double get pendingTotal => _num('pending_total').toDouble();
  int get pendingCount => _num('pending_count').toInt();
  double get listedTotal => _num('listed_total').toDouble();
  int get listedCount => _num('listed_count').toInt();
  int get returnCount => _num('return_count').toInt();
  int get refundedCount => _num('refunded_count').toInt();
  double get reimbursedTotal => _num('reimbursed_total').toDouble();
  double get unreimbursedTotal => _num('unreimbursed_total').toDouble();

  List<Map<String, dynamic>> _list(String key) =>
      ((raw[key] as List?) ?? const []).map((e) => (e as Map).cast<String, dynamic>()).toList();

  List<Map<String, dynamic>> get needsDescription => _list('needs_description');
  List<Map<String, dynamic>> get needsPhotos => _list('needs_photos');
  List<Map<String, dynamic>> get needsPacking => _list('needs_packing');
  List<Map<String, dynamic>> get upcomingDeadlines => _list('upcoming_deadlines');
  List<Map<String, dynamic>> get listedItems => _list('listed_items');
  List<Map<String, dynamic>> get monthlyTrend => _list('monthly_trend');

  /// Items past the deadstock threshold (`Item` + `days_listed`/`is_stale`),
  /// items overdue on a pending payment, and Returns overdue on their
  /// return-by date - all three drive the Inventory row highlighting
  /// (`.stale`/`.overdue` in the old app's style.css) via their `id`s, not
  /// recomputed client-side so this can never disagree with the Dashboard's
  /// own alert panels.
  List<Map<String, dynamic>> get staleItems => _list('stale_items');
  List<Map<String, dynamic>> get overduePayments => _list('overdue_payments');
  List<Map<String, dynamic>> get overdueReturns => _list('overdue_returns');
}
