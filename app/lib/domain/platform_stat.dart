class PlatformStat {
  const PlatformStat({
    required this.platform,
    required this.revenue,
    required this.profit,
    required this.soldCount,
    required this.paidCount,
    required this.returnCount,
    required this.avgDaysToSell,
    required this.avgDiscountPercent,
    required this.sellThroughRate,
    required this.feePercent,
    required this.refundCount,
    required this.valueLost,
  });

  factory PlatformStat.fromJson(Map<String, dynamic> json) {
    double? nullableDouble(String key) => (json[key] as num?)?.toDouble();
    return PlatformStat(
      platform: json['platform'] as String? ?? '',
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0,
      profit: (json['profit'] as num?)?.toDouble() ?? 0,
      soldCount: (json['sold_count'] as num?)?.toInt() ?? 0,
      paidCount: (json['paid_count'] as num?)?.toInt() ?? 0,
      returnCount: (json['return_count'] as num?)?.toInt() ?? 0,
      avgDaysToSell: nullableDouble('avg_days_to_sell'),
      avgDiscountPercent: nullableDouble('avg_discount_percent'),
      sellThroughRate: nullableDouble('sell_through_rate'),
      feePercent: nullableDouble('fee_percent'),
      refundCount: (json['refund_count'] as num?)?.toInt() ?? 0,
      valueLost: (json['value_lost'] as num?)?.toDouble() ?? 0,
    );
  }

  final String platform;
  final double revenue;
  final double profit;
  final int soldCount;
  final int paidCount;
  final int returnCount;
  final double? avgDaysToSell;
  final double? avgDiscountPercent;
  final double? sellThroughRate;
  final double? feePercent;
  final int refundCount;
  final double valueLost;
}
