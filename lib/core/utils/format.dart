import 'package:intl/intl.dart';

import '../database/tables.dart';

final _eur = NumberFormat.currency(symbol: '€', decimalDigits: 2);

String formatEur(double v) => _eur.format(v);

String _trim(double v) {
  if ((v - v.roundToDouble()).abs() < 0.005) return v.round().toString();
  final s = v.toStringAsFixed(2);
  return s.endsWith('0') ? s.substring(0, s.length - 1) : s;
}

/// "1000ml", "1kg", "250g", "3 pcs".
String formatQty(double q, BaseUnit unit) {
  switch (unit) {
    case BaseUnit.g:
      return q >= 1000 ? '${_trim(q / 1000)}kg' : '${_trim(q)}g';
    case BaseUnit.ml:
      return '${_trim(q)}ml';
    case BaseUnit.pcs:
      return '${_trim(q)} pcs';
  }
}

/// Price per kg / L / piece, from a price per base unit.
String formatUnitPrice(double unitPrice, BaseUnit unit) {
  switch (unit) {
    case BaseUnit.g:
      return '${formatEur(unitPrice * 1000)}/kg';
    case BaseUnit.ml:
      return '${formatEur(unitPrice * 1000)}/L';
    case BaseUnit.pcs:
      return '${formatEur(unitPrice)}/pc';
  }
}

final _dateFmt = DateFormat.yMMMd();
String formatDate(DateTime d) => _dateFmt.format(d);

/// Whole calendar days from today until [d] (negative when in the past).
int daysUntil(DateTime d, [DateTime? now]) {
  final n = now ?? DateTime.now();
  // Compared as UTC dates: local midnights are 23 or 25 hours apart across a
  // daylight-saving change, which made .inDays lose a day in spring.
  return DateTime.utc(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
}

/// Drops the floating-point residue of added prices (3.3000000000000003).
double roundToCents(double v) => (v * 100).roundToDouble() / 100;

/// "Expired", "Expires today", "Expires tomorrow" or "5d left".
String expiryLabel(int daysLeft) => daysLeft < 0
    ? 'Expired'
    : daysLeft == 0
    ? 'Expires today'
    : daysLeft == 1
    ? 'Expires tomorrow'
    : '${daysLeft}d left';

/// Parses user-typed decimals, accepting both `,` and `.`.
double? parseDecimal(String? s) {
  if (s == null) return null;
  return double.tryParse(s.trim().replaceAll(',', '.'));
}
