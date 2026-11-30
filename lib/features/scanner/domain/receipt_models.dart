import '../../../core/database/app_database.dart';

class ParsedLine {
  ParsedLine({
    required this.rawText,
    required this.description,
    required this.price,
    this.count = 1,
    this.packQty,
    this.packUnit,
    this.matchedItemId,
    this.matchScore = 0,
  });

  final String rawText;

  /// Cleaned description (price, tax code and leading count stripped).
  final String description;
  final double price;

  /// Number of packs bought (`x2`, `2x`, leading count).
  final int count;

  /// Pack size found in the text, already in base units.
  final double? packQty;
  final BaseUnit? packUnit;

  final int? matchedItemId;
  final double matchScore;

  /// Total quantity in base units, when the receipt text gave a pack size.
  double? get totalQty => packQty == null ? null : packQty! * count;
}

class ParsedReceipt {
  ParsedReceipt({
    required this.lines,
    this.storeText,
    this.supermarket,
    this.date,
    this.total,
    this.rawText = '',
  });

  final List<ParsedLine> lines;

  /// The header line the store was recognised from (e.g. "Continente Modelo").
  final String? storeText;
  final Supermarket? supermarket;
  final DateTime? date;

  /// Total printed on the receipt, if found.
  final double? total;
  final String rawText;

  double get linesTotal => lines.fold<double>(0, (s, l) => s + l.price);
}
