/// Small, dependency-free formatting helpers (no `intl` in this project's
/// pubspec) mirroring `stc-old-frontend/static/js/format.js`'s `fC`/`fD`
/// conventions closely enough that porting old-app logic (e.g. the
/// Calculator) doesn't also require inventing new formatting rules.
library;

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

/// Always 2dp with a leading currency symbol, treating null as 0 - mirrors
/// `fC()` in format.js.
String formatCurrency(String symbol, num? amount) => '$symbol${(amount ?? 0).toStringAsFixed(2)}';

/// Long date format ("4 Jul 2026") for a "YYYY-MM-DD" date-only string -
/// mirrors `fD()` in format.js.
String formatDate(String? date) {
  if (date == null || date.isEmpty) return '';
  final parts = date.split('-');
  if (parts.length < 3) return date;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2].substring(0, 2));
  if (year == null || month == null || day == null || month < 1 || month > 12) return date;
  return '$day ${_months[month - 1]} $year';
}

/// Format a due date (`status_date`) that may be date-only ("YYYY-MM-DD",
/// from a due date entered with no time) or have a time attached
/// ("YYYY-MM-DD HH:MM:00") - mirrors `fDue()` in format.js. Unlike
/// [formatDate], a value with a time attached is a "wall clock" value the
/// user typed in, so it's formatted as-is with no UTC/timezone conversion.
String formatDue(String? date) {
  if (date == null || date.isEmpty) return '';
  if (date.length <= 10) return formatDate(date);
  final parsed = DateTime.tryParse(date.replaceFirst(' ', 'T'));
  if (parsed == null) return date;
  final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
  final period = parsed.hour < 12 ? 'am' : 'pm';
  return '${parsed.day} ${_months[parsed.month - 1]} ${parsed.year}, $hour:${parsed.minute.toString().padLeft(2, '0')}$period';
}

/// "Jul 26" for a "YYYY-MM" month key - mirrors the month-axis label in
/// `monthlyBarChartSVG()` in format.js.
String formatMonthLabel(String yearMonth) {
  final parts = yearMonth.split('-');
  if (parts.length < 2) return yearMonth;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  if (year == null || month == null || month < 1 || month > 12) return yearMonth;
  return '${_months[month - 1]} ${(year % 100).toString().padLeft(2, '0')}';
}
