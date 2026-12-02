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
    this.code,
    this.unitPrice,
    this.weighed = false,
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

  /// Article code printed on tabular invoices; the same product keeps its
  /// code across overlapping photos, whatever the OCR does to its name.
  final String? code;

  /// Price of one unit as the receipt prints it (per kg for weighed goods).
  final double? unitPrice;

  /// Sold by weight: [packQty] is the weighed amount in grams.
  final bool weighed;

  final int? matchedItemId;
  final double matchScore;

  /// Quantity bought as the receipt counts it: units, or kilograms if weighed.
  double get receiptQty =>
      weighed && packQty != null ? packQty! / 1000 : count.toDouble();

  /// Price of one unit (per kg when weighed), from the receipt or derived.
  double get displayUnitPrice =>
      unitPrice ?? (receiptQty > 0 ? price / receiptQty : price);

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
    this.notice,
    this.totalCandidates = const [],
  });

  final List<ParsedLine> lines;

  /// The header line the store was recognised from (e.g. "Continente Modelo").
  final String? storeText;
  final Supermarket? supermarket;
  final DateTime? date;

  /// Total printed on the receipt, if found.
  final double? total;
  final String rawText;

  /// Something the user should know about how the receipt was read (e.g. the
  /// cloud reader failed and on-device OCR was used instead).
  final String? notice;

  /// Every amount printed on a "total" row. OCR often merges the VAT summary
  /// into the same row, so the real total is chosen later, against the items.
  final List<double> totalCandidates;

  double get linesTotal => lines.fold<double>(0, (s, l) => s + l.price);
}
