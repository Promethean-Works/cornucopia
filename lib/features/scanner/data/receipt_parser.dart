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
    r'\b(?:iva|nif|tax|cash|visa|change|troco)\b|'
    r'\b(?:sub-?total|numer|multibanco|mastercard|contribuinte|desconto|poupan|'
    r'cart[aã]o|entregue|payment|pagamento|receipt|recibo|fatura|invoice)',
    caseSensitive: false,
  );
  static final _totalRe = RegExp(
    r'\b(?:tot(?:al|ale|ali|ales|ais|e)?|totaal|summe|gesamt|zwischensumme|'
    r'razem|suma|celkem|summa|ialt|toplam|somme|montant|importe|importo|'
    r'betrag|amount|a\s*pagar)\b',
    caseSensitive: false,
  );

  /// Words that label a non-item row (totals, payment, tax, change, receipts).
  /// A description made only of these is a summary row, not a product.
  static const _nonItemWords = {
    'a',
    'pagar',
    'pago',
    'pagado',
    'pagamento',
    'total',
    'totais',
    'totali',
    'totale',
    'totales',
    'subtotal',
    'subtotale',
    'subtotais',
    'summe',
    'gesamt',
    'totaal',
    'razem',
    'suma',
    'celkem',
    'summa',
    'ialt',
    'toplam',
    'somme',
    'betrag',
    'zwischensumme',
    'importe',
    'importo',
    'amount',
    'montant',
    'iva',
    'tax',
    'taxa',
    'imposto',
    'nif',
    'contribuinte',
    'troco',
    'change',
    'cash',
    'visa',
    'mastercard',
    'multibanco',
    'mb',
    'way',
    'ifthenpay',
    'cartao',
    'cartoes',
    'debito',
    'credito',
    'entregue',
    'entrega',
    'desconto',
    'poupanca',
    'pontos',
    'cashback',
    'lealdade',
    'recibo',
    'fatura',
    'invoice',
    'receipt',
    'obrigado',
    'obrigada',
    'thanks',
    'thank',
    'you',
    'visita',
    'senha',
    'talao',
    'cupom',
    'numer',
    'saldo',
  };

  ParsedReceipt parse(List<String> rawLines) {
    final lines = rawLines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final (store, storeText) = _detectStore(lines);
    final items = _parseItems(lines);
    final candidates = totalCandidates(lines);
    return ParsedReceipt(
      lines: items,
      storeText: storeText,
      supermarket: store,
      date: _detectDate(lines),
      total: pickTotal(
        candidates,
        items.fold<double>(0, (s, l) => s + l.price),
        fallback: _detectTotal(lines),
      ),
      totalCandidates: candidates,
      rawText: lines.join('\n'),
    );
  }

  // ---- Structured input (vision model) --------------------------------------

  /// Finds the known supermarket whose name appears in [text].
  Supermarket? supermarketByName(String? text) {
    if (text == null) return null;
    final n = normalize(text);
    if (n.isEmpty) return null;
    for (final s in supermarkets) {
      final names = {normalize(s.displayName), s.slug.replaceAll('_', ' ')};
      if (names.any((name) => name.isNotEmpty && n.contains(name))) return s;
    }
    return null;
  }

  /// Builds a [ParsedLine] from an already-structured receipt row, matching
  /// [description] against known items. [weightKg] marks weighed goods.
  ParsedLine lineFromStructured({
    required String description,
    required double price,
    double quantity = 1,
    double? weightKg,
  }) {
    final desc = description.replaceAll(RegExp(r'\s+'), ' ').trim();
    final pack = parsePackSize(desc);
    final match = _bestMatch(desc);
    return ParsedLine(
      rawText: desc,
      description: desc,
      price: price,
      count: weightKg != null ? 1 : quantity.round().clamp(1, 999),
      packQty: weightKg != null ? weightKg * 1000 : pack?.qty,
      packUnit: weightKg != null ? BaseUnit.g : pack?.unit,
      matchedItemId: match?.$1,
      matchScore: match?.$2 ?? 0,
      weighed: weightKg != null,
      unitPrice: weightKg != null
          ? price / weightKg
          : price / quantity.clamp(1, 999),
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
    // A later date is a return-by or expiry date, not when it was bought.
    final latest = DateTime.now().add(const Duration(days: 1));
    return date.month == m && date.isBefore(latest) ? date : null;
  }

  /// Every amount on a row that says "total" (not "subtotal").
  static List<double> totalCandidates(List<String> lines) => [
    for (final line in lines)
      if (_totalRe.hasMatch(line) &&
          !RegExp('sub', caseSensitive: false).hasMatch(line))
        for (final m in _priceRe.allMatches(line)) _toDouble(m.group(1)!),
  ];

  /// The printed total is the candidate that the items add up to. A row such
  /// as `TOTAL 23 111,69 25,69` (VAT summary) offers wrong candidates, so go
  /// by the items; when none is close, the largest candidate is the grand
  /// total.
  static double? pickTotal(
    List<double> candidates,
    double itemsSum, {
    double? fallback,
  }) {
    final positive = candidates.where((c) => c > 0).toList();
    if (positive.isEmpty) return fallback;
    if (itemsSum > 0) {
      positive.sort(
        (a, b) => (a - itemsSum).abs().compareTo((b - itemsSum).abs()),
      );
      if ((positive.first - itemsSum).abs() <= itemsSum * 0.08) {
        return positive.first;
      }
    }
    return positive.reduce((a, b) => a > b ? a : b);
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
    final tabular = _parseTabular(lines);
    if (tabular != null) return tabular;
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
      // Count and pack size can sit after the price ("LEITE 2,30 x2").
      final count = parseMultiplier(line);
      final pack = parsePackSize(line);
      desc = stripPackSize(desc)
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
      // Summary rows ("TOTAL", "A PAGAR", "TOTALE", "SUMME") carry a price but
      // are not products.
      if (_isNonItemDescription(desc)) continue;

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

  // ---- Tabular invoices ----------------------------------------------------
  //
  // Itemised-invoice layout (common on invoice-style receipts in Southern and
  // Central Europe): every product opens with an article code, then columns
  // for quantity, unit price, value, VAT % and unit price incl. VAT, spread
  // over one or two printed rows:
  //
  //   100234.1 BREAD LOAF               2,10  6,0  2,23
  //            1,000
  //   100871.1 BEEF CHUCK
  //            2,866   11,49   32,93  6,0  12,18

  static final _recordStartRe = RegExp(
    r'^(?:\d[.\s]{1,2})?\W{0,3}(\d{3,7})[.,]?\s?\S?\s+(?=\S*[A-Za-zÀ-ÿ])(.+)$',
  );
  // Fallback for a code smothered in junk characters ("I. -62.1 MILK ..."):
  // up to five stray characters, then 2+ digits and a `.x` suffix.
  static final _recordStartLooseRe = RegExp(
    r'^.{0,5}?(\d{2,7})[.,]\S\s+(?=\S*[A-Za-zÀ-ÿ])(.+)$',
  );
  static final _numberRe = RegExp(r'(?<![\w.,])(\d{1,5})[.,](\d{1,3})(?![\w])');
  static final _recordEndRe = RegExp(
    r'^\W*(?:total|totais|totale|totales|summe|sum|subtotal|zwischensumme|'
    r'resumo|resumen|riepilogo|mwst|ust|tva|iva|vat|tax|taxa|isen[cç]|'
    r'valid|payment|pagamento|zahlung|paiement|pagamento|change|troco|cash)',
    caseSensitive: false,
  );

  /// Reads a receipt printed as article-code records. Returns `null` when the
  /// text is not in that layout (fewer than three records), so the generic
  /// price-per-line reader takes over.
  List<ParsedLine>? _parseTabular(List<String> lines) {
    final records = <_Record>[];
    _Record? current;
    var carriedQty = <String>[];
    for (final line in lines) {
      final start =
          _recordStartRe.firstMatch(line) ??
          _recordStartLooseRe.firstMatch(line);
      if (start != null && !_recordEndRe.hasMatch(line)) {
        current = _Record(line, start.group(2)!, start.group(1)!);
        // A quantity printed above its article belongs to this one.
        current.numbers.addAll(carriedQty);
        carriedQty = [];
        records.add(current);
        current.addNumbers(start.group(2)!);
        continue;
      }
      if (current == null) continue;
      if (_recordEndRe.hasMatch(line)) {
        current = null;
        continue;
      }
      // The columns of an article are numbers. A line with a real word in it
      // (a header, an address, a total in any language) is not part of the
      // article above: stop, or its digits would be read as that article's.
      if (RegExp(r'[A-Za-zÀ-ÿ]{4,}').hasMatch(line)) {
        current = null;
        continue;
      }
      final nums = _numberRe.allMatches(line).toList();
      // A lone `1,000` right after a complete record is the next article's qty.
      if (nums.length == 1 &&
          nums.first.group(2)!.length == 3 &&
          line.trim().length <= nums.first.group(0)!.length + 2 &&
          current.hasQty) {
        carriedQty.add(nums.first.group(0)!);
        continue;
      }
      current.addNumbers(line);
      current.raw += '\n$line';
    }
    if (records.length < 3) return null;

    final out = <ParsedLine>[];
    for (final r in records) {
      final line = _recordToLine(r);
      if (line != null) out.add(line);
    }
    return out;
  }

  ParsedLine? _recordToLine(_Record r) {
    final fields = r.fields();
    if (fields.unit == null && fields.value == null) return null;

    // Description: the text before the first number column.
    var desc = r.firstText;
    final cut = _numberRe.firstMatch(desc);
    if (cut != null) desc = desc.substring(0, cut.start);
    final pack = parsePackSize(desc);
    desc = stripPackSize(desc)
        .replaceAll(RegExp(r'[^A-Za-zÀ-ÿ0-9.,%/ ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (desc.isEmpty || _isNonItemDescription(desc)) return null;

    var qty = fields.qty ?? 1;
    // A fractional quantity is a weight; an integer one is a count.
    final tokenIsWeight = fields.qty != null && !_isWhole(fields.qty!);
    final unit = fields.unit;
    final vat0 = fields.vat;
    var total = unit != null
        ? qty * unit
        : vat0 != null
        ? fields.value! * (1 + vat0 / 100)
        : fields.value!;
    // value (ex-VAT) x (1 + VAT) keeps the cents the printed unit price lost
    // to rounding; trust it while it agrees with qty x unit.
    final value = fields.value;
    final vat = fields.vat;
    if (unit != null && value != null && vat != null) {
      final exact = value * (1 + vat / 100);
      if ((exact - total).abs() <= total * 0.03 + 0.02) {
        total = exact;
      } else if (!tokenIsWeight) {
        // The quantity was lost or misread, but the row value is a whole
        // multiple of the unit price: the arithmetic of two columns beats one
        // misread token, and that multiple is the quantity.
        final k = exact / unit;
        if (k >= 0.99 && (k - k.roundToDouble()).abs() <= 0.03 * k) {
          qty = k.roundToDouble();
          total = exact;
        }
      }
    }
    final weighed = !_isWhole(qty);
    total = (total * 100).round() / 100;
    if (total <= 0) return null;

    final match = _bestMatch(desc);
    return ParsedLine(
      rawText: r.raw,
      description: desc,
      price: total,
      count: weighed ? 1 : qty.round().clamp(1, 999),
      packQty: weighed ? qty * 1000 : pack?.qty,
      packUnit: weighed ? BaseUnit.g : pack?.unit,
      matchedItemId: match?.$1,
      matchScore: match?.$2 ?? 0,
      code: r.code,
      unitPrice: unit,
      weighed: weighed,
    );
  }

  static bool _isWhole(double v) => (v - v.roundToDouble()).abs() <= 0.0005;

  /// True when [desc] is made only of summary-row words (or is empty).
  static bool _isNonItemDescription(String desc) {
    final words = normalize(desc)
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList();
    return words.isEmpty || words.every(_nonItemWords.contains);
  }

  /// Drops lines that re-appear in a later photo of the same receipt.
  ///
  /// Overlapping photos of one receipt repeat the same rows; duplicates *within*
  /// a single photo are kept, since a receipt can legitimately list the same
  /// product twice.
  static List<ParsedLine> dedupeAcrossImages(List<List<ParsedLine>> perImage) {
    final out = <ParsedLine>[];
    final seen = <List<ParsedLine>>[];
    for (final lines in perImage) {
      for (final line in lines) {
        final repeated = seen.any(
          (earlier) => earlier.any((prev) => _sameLine(prev, line)),
        );
        if (!repeated) out.add(line);
      }
      seen.add(lines);
    }
    return out;
  }

  /// Same product at the same price, allowing for OCR noise in the name.
  static bool _sameLine(ParsedLine a, ParsedLine b) {
    final x = normalize(a.description);
    final y = normalize(b.description);
    // Tabular invoices: the article code identifies the product even when
    // OCR garbles its name and price differently in each photo.
    final ca = a.code, cb = b.code;
    if (ca != null && cb != null) {
      if (ca == cb) return true;
      if (_withinOneEdit(ca, cb)) {
        // A digit dropped or swapped by OCR: same article when the price
        // agrees, or when the names clearly do.
        if ((a.price - b.price).abs() <= 0.005 || similarity(x, y) >= 0.6) {
          return true;
        }
      }
    }
    if ((a.price - b.price).abs() > 0.005) return false;
    if (x.isEmpty || y.isEmpty) return false;
    return x == y || similarity(x, y) >= 0.85;
  }

  /// True when [a] and [b] differ by at most one inserted, dropped or changed
  /// character (OCR drops and swaps digits).
  static bool _withinOneEdit(String a, String b) {
    if ((a.length - b.length).abs() > 1) return false;
    var i = 0, j = 0, edits = 0;
    while (i < a.length && j < b.length) {
      if (a[i] == b[j]) {
        i++;
        j++;
        continue;
      }
      if (++edits > 1) return false;
      if (a.length > b.length) {
        i++;
      } else if (a.length < b.length) {
        j++;
      } else {
        i++;
        j++;
      }
    }
    return edits + (a.length - i) + (b.length - j) <= 1;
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

/// Numbers collected from one article record of a tabular receipt.
class _Record {
  _Record(this.raw, this.firstText, this.code);
  String raw;
  final String firstText;
  final String code;

  /// Every number on the record, in print order.
  final List<String> numbers = [];

  static final _qtyRe = RegExp(r'[.,]\d{3}$');
  static final _moneyRe = RegExp(r'[.,]\d{2}$');
  // A VAT rate column: whole-number rates in use across the EU, plus the
  // half-point ones (2.5, 5.5, 9.5, 13.5). Read as a rate only with one decimal,
  // the way receipts print the column ("23,0", "5,5").
  static final _vatTokenRe = RegExp(
    r'^(?:(?:0|4|5|6|7|8|9|10|12|13|14|15|16|17|18|19|20|21|22|23|24|25|27)'
    r'[.,]0|(?:2|5|9|13)[.,]5)$',
  );

  bool get hasQty => numbers.any(_qtyRe.hasMatch);

  void addNumbers(String text) {
    for (final m in ReceiptParser._numberRe.allMatches(text)) {
      numbers.add(m.group(0)!);
    }
  }

  static double _d(String s) => double.parse(s.replaceAll(',', '.'));

  ({double? qty, double? unit, double? value, double? vat}) fields() {
    final qtyTok = numbers.where(_qtyRe.hasMatch);
    final qty = qtyTok.isEmpty ? null : _d(qtyTok.first);

    // Columns read left to right: [unit ex-VAT, value ex-VAT] VAT% [unit incl.
    // VAT]. The VAT column splits them, so a misread unit price after it is
    // recovered from the value before it.
    final vi = numbers.lastIndexWhere(_vatTokenRe.hasMatch);
    if (vi >= 0) {
      final before = [
        for (final n in numbers.sublist(0, vi))
          if (_moneyRe.hasMatch(n)) _d(n),
      ];
      final after = [
        for (final n in numbers.sublist(vi + 1))
          if (_moneyRe.hasMatch(n)) _d(n),
      ];
      if (before.isNotEmpty || after.isNotEmpty) {
        return (
          qty: qty,
          unit: after.isEmpty ? null : after.first,
          value: before.isEmpty ? null : before.last,
          vat: _d(numbers[vi]),
        );
      }
    }

    // No readable VAT column: take the last money value as the unit price.
    final money = [
      for (final n in numbers)
        if (_moneyRe.hasMatch(n)) _d(n),
    ];
    return (
      qty: qty,
      unit: money.isEmpty ? null : money.last,
      value: money.length >= 3 ? money[money.length - 2] : null,
      vat: null,
    );
  }
}
