import 'package:string_similarity/string_similarity.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/quantity_parser.dart';
import '../domain/receipt_models.dart';

/// A name a receipt line can be matched against (item name or learned alias).
class MatchCandidate {
  const MatchCandidate(this.name, this.itemId);
  final String name;
  final int itemId;
}

/// Pure-Dart heuristic receipt parser: no Flutter, no I/O, fully unit-testable.
class ReceiptParser {
  ReceiptParser({
    required this.supermarkets,
    required this.candidates,
    this.matchThreshold = 0.5,
  });

  final List<Supermarket> supermarkets;
  final List<MatchCandidate> candidates;
  final double matchThreshold;

  // A price is `12,34`; `0.75L` / `1,50kg` are pack sizes, not prices.
  static final _priceRe = RegExp(
    r'(-?\d{1,4}[.,]\d{2})(?!\d|\s?(?:kg|gr|g|ml|cl|lt|l)\b)',
    caseSensitive: false,
  );
  static final _dateRes = <RegExp>[
    RegExp(r'\b(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})\b'),
    RegExp(r'\b(\d{1,2})[-/.](\d{1,2})[-/.](\d{4}|\d{2})\b'),
  ];
  static final _skipRe = RegExp(
    r'\b(?:iva|nif|tax|cash|visa|change|total|troco)\b|'
    r'\b(?:sub-?total|numer|multibanco|mastercard|contribuinte|desconto|poupan|'
    r'cart[aã]o|entregue|payment|pagamento|receipt|recibo|fatura|invoice|a pagar)',
    caseSensitive: false,
  );
  static final _totalRe = RegExp(r'\btotal\b|a pagar', caseSensitive: false);

  ParsedReceipt parse(List<String> rawLines) {
    final lines = rawLines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final (store, storeText) = _detectStore(lines);
    return ParsedReceipt(
      lines: _parseItems(lines),
      storeText: storeText,
      supermarket: store,
      date: _detectDate(lines),
      total: _detectTotal(lines),
      rawText: lines.join('\n'),
    );
  }

  // ---- Header --------------------------------------------------------------

  (Supermarket?, String?) _detectStore(List<String> lines) {
    final header = lines.take(10).toList();
    for (final line in header) {
      final n = normalize(line);
      for (final s in supermarkets) {
        final names = {normalize(s.displayName), s.slug.replaceAll('_', ' ')};
        if (names.any((name) => n.contains(name))) {
          return (
            s,
            _titleCase(line.replaceAll(RegExp(r'[^\w\s\-.À-ÿ]'), '').trim()),
          );
        }
      }
    }
    return (null, header.isEmpty ? null : header.first);
  }

  DateTime? _detectDate(List<String> lines) {
    for (final line in lines) {
      final iso = _dateRes[0].firstMatch(line);
      if (iso != null) {
        final d = _safeDate(
          int.parse(iso.group(1)!),
          int.parse(iso.group(2)!),
          int.parse(iso.group(3)!),
        );
        if (d != null) return d;
      }
      final dmy = _dateRes[1].firstMatch(line);
      if (dmy != null) {
        var year = int.parse(dmy.group(3)!);
        if (year < 100) year += 2000;
        final d = _safeDate(
          year,
          int.parse(dmy.group(2)!),
          int.parse(dmy.group(1)!),
        );
        if (d != null) return d;
      }
    }
    return null;
  }

  DateTime? _safeDate(int y, int m, int d) {
    if (m < 1 || m > 12 || d < 1 || d > 31 || y < 2000 || y > 2100) return null;
    final date = DateTime(y, m, d);
    return date.month == m ? date : null;
  }

  double? _detectTotal(List<String> lines) {
    for (final line in lines.reversed) {
      if (_totalRe.hasMatch(line) &&
          !RegExp('sub', caseSensitive: false).hasMatch(line)) {
        final prices = _priceRe.allMatches(line).toList();
        if (prices.isNotEmpty) return _toDouble(prices.last.group(1)!);
      }
    }
    return null;
  }

  // ---- Line items ----------------------------------------------------------

  List<ParsedLine> _parseItems(List<String> lines) {
    final out = <ParsedLine>[];
    for (final line in lines) {
      if (_skipRe.hasMatch(line)) continue;
      final prices = _priceRe.allMatches(line).toList();
      if (prices.isEmpty) continue;
      final priceMatch = prices.last;
      final price = _toDouble(priceMatch.group(1)!);
      if (price <= 0) continue;

      // Description is everything before the price.
      var desc = line.substring(0, priceMatch.start);
      // Drop earlier unit prices ("2 x 1,15") from the description.
      desc = desc.replaceAll(_priceRe, ' ');
      final count = parseMultiplier(desc);
      final pack = parsePackSize(desc);
      desc = desc
          .replaceFirst(
            RegExp(r'^\s*\d{1,2}\s?x?\s+(?=[A-Za-zÀ-ÿ])', caseSensitive: false),
            '',
          )
          .replaceAll(
            RegExp(r'(?:^|\s)x\s?\d{1,2}\b', caseSensitive: false),
            ' ',
          )
          .replaceAll(RegExp(r'[^A-Za-zÀ-ÿ0-9.,%/ ]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      desc = stripPackSize(desc);
      if (RegExp(r'[A-Za-zÀ-ÿ]{2,}').allMatches(desc).isEmpty) continue;

      final match = _bestMatch(desc);
      out.add(
        ParsedLine(
          rawText: line,
          description: desc,
          price: price,
          count: count,
          packQty: pack?.qty,
          packUnit: pack?.unit,
          matchedItemId: match?.$1,
          matchScore: match?.$2 ?? 0,
        ),
      );
    }
    return out;
  }

  // ---- Fuzzy matching ------------------------------------------------------

  (int, double)? _bestMatch(String description) {
    final target = normalize(description);
    if (target.isEmpty) return null;
    int? bestId;
    var best = 0.0;
    for (final c in candidates) {
      final n = normalize(c.name);
      final score = n == target ? 1.0 : similarity(target, n);
      if (score > best) {
        best = score;
        bestId = c.itemId;
      }
    }
    return bestId != null && best >= matchThreshold ? (bestId, best) : null;
  }

  /// Token similarity with prefix matching (so `virg` ~ `virgin`, `ext` ~
  /// `extra`), blended with whole-string Dice similarity.
  static double similarity(String a, String b) {
    final ta = a.split(' ').where((t) => t.isNotEmpty).toList();
    final tb = b.split(' ').where((t) => t.isNotEmpty).toList();
    if (ta.isEmpty || tb.isEmpty) return 0;
    var matched = 0.0;
    for (final x in ta) {
      var bestToken = 0.0;
      for (final y in tb) {
        double s;
        if (x == y) {
          s = 1;
        } else if (x.length >= 3 &&
            y.length >= 3 &&
            (y.startsWith(x) || x.startsWith(y))) {
          s = 0.9;
        } else {
          s = x.similarityTo(y);
          if (s < 0.75) s = 0;
        }
        if (s > bestToken) bestToken = s;
      }
      matched += bestToken;
    }
    final tokenScore = 2 * matched / (ta.length + tb.length);
    return tokenScore > a.similarityTo(b) ? tokenScore : a.similarityTo(b);
  }

  static const _accents = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };

  /// Lowercases, strips accents, pack sizes / counts and punctuation.
  static String normalize(String s) {
    var out = s.toLowerCase().split('').map((c) => _accents[c] ?? c).join();
    out = out
        .replaceAll(
          RegExp(r'\d+(?:[.,]\d+)?\s?(kg|gr|g|ml|cl|lt|l|un|uni|pcs|pc)\b'),
          ' ',
        )
        .replaceAll(RegExp(r'\bx\s?\d+\b'), ' ')
        .replaceAll(RegExp(r'[^a-z ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return out;
  }

  static double _toDouble(String s) => double.parse(s.replaceAll(',', '.'));

  static String _titleCase(String s) => s
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');
}
