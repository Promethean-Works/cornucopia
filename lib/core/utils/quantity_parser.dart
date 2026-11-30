import '../database/tables.dart';

class ParsedQuantity {
  const ParsedQuantity(this.qty, this.unit);
  final double qty;
  final BaseUnit unit;

  @override
  String toString() => 'ParsedQuantity($qty ${unit.label})';
}

final _packRe = RegExp(
  r'(\d+(?:[.,]\d+)?)\s?(kg|gr|g|ml|cl|lt|l|un|uni|pcs|pc)\b',
  caseSensitive: false,
);

/// Finds a pack size such as `0.75L`, `500g`, `1kg`, `33cl` and converts it to
/// base units (g / ml / pcs). Returns `null` when none is present.
ParsedQuantity? parsePackSize(String text) {
  final m = _packRe.firstMatch(text);
  if (m == null) return null;
  final n = double.tryParse(m.group(1)!.replaceAll(',', '.'));
  if (n == null) return null;
  switch (m.group(2)!.toLowerCase()) {
    case 'kg':
      return ParsedQuantity(n * 1000, BaseUnit.g);
    case 'g':
    case 'gr':
      return ParsedQuantity(n, BaseUnit.g);
    case 'l':
    case 'lt':
      return ParsedQuantity(n * 1000, BaseUnit.ml);
    case 'cl':
      return ParsedQuantity(n * 10, BaseUnit.ml);
    case 'ml':
      return ParsedQuantity(n, BaseUnit.ml);
    default:
      return ParsedQuantity(n, BaseUnit.pcs);
  }
}

/// Removes pack-size tokens (`500g`, `0.75L`) from [text].
String stripPackSize(String text) =>
    text.replaceAll(_packRe, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

final _suffixMulRe = RegExp(r'(?:^|\s)x\s?(\d{1,2})\b', caseSensitive: false);
final _prefixMulRe = RegExp(r'^\s*(\d{1,2})\s?x\s', caseSensitive: false);
final _leadingCountRe = RegExp(r'^\s*(\d{1,2})\s+(?=[A-Za-zÀ-ÿ])');

/// Number of packs on a receipt line: `x2`, `2x`, or a leading count (`2 MILK`).
int parseMultiplier(String text) {
  final suffix = _suffixMulRe.firstMatch(text);
  if (suffix != null) return int.parse(suffix.group(1)!);
  final prefix = _prefixMulRe.firstMatch(text);
  if (prefix != null) return int.parse(prefix.group(1)!);
  final lead = _leadingCountRe.firstMatch(text);
  if (lead != null) return int.parse(lead.group(1)!);
  return 1;
}
