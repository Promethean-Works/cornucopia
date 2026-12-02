import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../domain/receipt_models.dart';
import 'receipt_parser.dart';

/// Sends one image plus a prompt to a vision model and returns its reply text
/// (JSON matching [LocalReceiptReader.schema]).
typedef SliceAsker = Future<String> Function(Uint8List jpeg, String prompt);

/// Reads receipt photos with an on-device vision model.
///
/// A long receipt photographed in one go is far too small for a vision encoder
/// to read, so each photo is cut into overlapping, roughly square sections;
/// the model reads each one and the rows are merged and de-duplicated.
class LocalReceiptReader {
  LocalReceiptReader({required this.ask});

  final SliceAsker ask;

  /// Response shape. Optional values use "" / 0 because the on-device
  /// structured-output dialect has no nullable unions.
  static const schema = {
    'type': 'object',
    'additionalProperties': false,
    'required': ['store', 'date', 'total', 'lines'],
    'properties': {
      'store': {'type': 'string'},
      'date': {'type': 'string'},
      'total': {'type': 'number'},
      'lines': {
        'type': 'array',
        'items': {
          'type': 'object',
          'additionalProperties': false,
          'required': ['description', 'quantity', 'weight_kg', 'total_price'],
          'properties': {
            'description': {'type': 'string'},
            'quantity': {'type': 'number'},
            'weight_kg': {'type': 'number'},
            'total_price': {'type': 'number'},
          },
        },
      },
    },
  };

  static String promptFor(int index, int count) =>
      'This image is section ${index + 1} of $count of a supermarket receipt. '
      'List every purchased product row that is fully visible. Skip a row cut '
      'off at the top or bottom edge (the neighbouring section shows it). For '
      'each row give: description exactly as printed; quantity (units bought, '
      '1 for goods sold by weight); weight_kg (weighed goods only, otherwise '
      '0); total_price (amount paid for the row including VAT - if the row '
      'shows a quantity and a unit price including VAT, multiply them). Do not '
      'list totals, tax summaries, payments, change, loyalty, addresses or '
      'other headers and footers. Also give store name, date as YYYY-MM-DD and the final total '
      'paid when visible in this section, else "" / 0. Never invent rows.';

  /// Reads [imagePaths] (photos of one receipt, top to bottom).
  Future<ParsedReceipt> read(
    List<String> imagePaths,
    ReceiptParser parser, {
    void Function(int done, int total)? onProgress,
    DateTime? now,
  }) async {
    final sections = <Uint8List>[];
    for (final path in imagePaths) {
      sections.addAll(await Isolate.run(() => slicePhoto(path)));
    }
    final perSection = <List<ParsedLine>>[];
    String? store;
    DateTime? date;
    final totals = <double>[];
    for (var i = 0; i < sections.length; i++) {
      final reply = await ask(sections[i], promptFor(i, sections.length));
      final data = _decode(reply);
      if (data != null) {
        perSection.add(_lines(data, parser));
        store ??= _cleanStore(data['store'] as String?);
        date ??= _saneDate(
          DateTime.tryParse((data['date'] as String?) ?? ''),
          now ?? DateTime.now(),
        );
        final t = (data['total'] as num?)?.toDouble() ?? 0;
        if (t > 0) totals.add(t);
      }
      onProgress?.call(i + 1, sections.length);
    }
    final lines = ReceiptParser.dedupeAcrossImages(perSection);
    return ParsedReceipt(
      lines: lines,
      storeText: store,
      supermarket: parser.supermarketByName(store),
      date: date,
      total: consensusTotal(totals),
      rawText: lines.map((l) => l.rawText).join('\n'),
    );
  }

  static const _placeholders = {
    'not visible',
    'n/a',
    'na',
    'none',
    'unknown',
    'supermarket',
    'store',
    'null',
  };

  static String? _cleanStore(String? raw) {
    final s = raw?.trim() ?? '';
    return s.isEmpty || _placeholders.contains(s.toLowerCase()) ? null : s;
  }

  /// A receipt is recent: anything older than a year or in the future is a
  /// misread or a guess.
  static DateTime? _saneDate(DateTime? d, DateTime now) {
    if (d == null) return null;
    final earliest = now.subtract(const Duration(days: 366));
    final latest = now.add(const Duration(days: 1));
    return d.isBefore(earliest) || d.isAfter(latest) ? null : d;
  }

  /// Sections that do not show the total tend to invent one, so take the value
  /// several sections agree on; on a tie the larger (the grand total).
  static double? consensusTotal(List<double> totals) {
    if (totals.isEmpty) return null;
    final votes = <int, int>{};
    for (final t in totals) {
      final cents = (t * 100).round();
      votes[cents] = (votes[cents] ?? 0) + 1;
    }
    final best = votes.entries.reduce((a, b) {
      if (a.value != b.value) return a.value > b.value ? a : b;
      return a.key >= b.key ? a : b;
    });
    return best.key / 100;
  }

  static Map<String, dynamic>? _decode(String reply) {
    final text = reply.trim();
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) return null;
    try {
      return jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;
    } on FormatException {
      return null;
    }
  }

  static List<ParsedLine> _lines(Map<String, dynamic> data, ReceiptParser p) {
    final out = <ParsedLine>[];
    for (final raw in (data['lines'] as List? ?? const [])) {
      if (raw is! Map) continue;
      final price = (raw['total_price'] as num?)?.toDouble() ?? 0;
      final desc = (raw['description'] as String?)?.trim() ?? '';
      if (price <= 0 || desc.isEmpty) continue;
      final weight = (raw['weight_kg'] as num?)?.toDouble() ?? 0;
      out.add(
        p.lineFromStructured(
          description: desc,
          price: price,
          quantity: (raw['quantity'] as num?)?.toDouble() ?? 1,
          weightKg: weight > 0 ? weight : null,
        ),
      );
    }
    return out;
  }

  /// Cuts a photo into upright, overlapping sections as JPEG bytes.
  static Future<List<Uint8List>> slicePhoto(String path) async {
    final source = await img.decodeImageFile(path);
    if (source == null) return const [];
    var image =
        source.exif.imageIfd.hasOrientation &&
            source.exif.imageIfd.orientation != 1
        ? img.bakeOrientation(source)
        : source;
    image = cropToPaper(image);
    final width = image.width.clamp(_minWidth, _maxWidth);
    if (image.width != width) image = img.copyResize(image, width: width);
    return sliceImage(image);
  }

  static const _minWidth = 900;
  static const _maxWidth = 1280;

  /// Receipts are photographed lying on a table, so much of the frame is not
  /// paper. Finds the bright vertical band (Otsu threshold on brightness) and
  /// crops to it; returns [image] untouched when no clear band exists.
  static img.Image cropToPaper(img.Image image) {
    final small = image.width > 240
        ? img.copyResize(
            image,
            width: 240,
            interpolation: img.Interpolation.average,
          )
        : image;
    final w = small.width;
    final h = small.height;
    final lum = List<int>.filled(w * h, 0);
    final hist = List<int>.filled(256, 0);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final px = small.getPixel(x, y);
        final l = (0.299 * px.r + 0.587 * px.g + 0.114 * px.b).round().clamp(
          0,
          255,
        );
        lum[y * w + x] = l;
        hist[l]++;
      }
    }
    // Otsu: the threshold that best separates dark background from paper.
    final n = w * h;
    var sumAll = 0.0;
    for (var i = 0; i < 256; i++) {
      sumAll += i * hist[i];
    }
    var wB = 0, best = 0.0, threshold = 128;
    var sumB = 0.0;
    for (var t = 0; t < 256; t++) {
      wB += hist[t];
      if (wB == 0) continue;
      final wF = n - wB;
      if (wF == 0) break;
      sumB += t * hist[t];
      final mB = sumB / wB;
      final mF = (sumAll - sumB) / wF;
      final between = wB * wF * (mB - mF) * (mB - mF);
      if (between > best) {
        best = between;
        threshold = t;
      }
    }
    // Columns that are mostly paper-bright.
    final bright = List<bool>.filled(w, false);
    for (var x = 0; x < w; x++) {
      var count = 0;
      for (var y = 0; y < h; y++) {
        if (lum[y * w + x] > threshold) count++;
      }
      bright[x] = count > h * 0.5;
    }
    // Widest run of bright columns, bridging small gaps (printed text).
    var bestStart = 0, bestLen = 0, start = -1, gap = 0;
    for (var x = 0; x <= w; x++) {
      final on = x < w && bright[x];
      if (on) {
        if (start < 0) start = x;
        gap = 0;
      } else if (start >= 0) {
        gap++;
        if (gap > w * 0.04 || x == w) {
          final end = x - gap + 1;
          if (end - start > bestLen) {
            bestLen = end - start;
            bestStart = start;
          }
          start = -1;
          gap = 0;
        }
      }
    }
    if (bestLen < w * 0.2 || bestLen > w * 0.92) return image;
    final pad = (w * 0.03).round();
    final x0 = (bestStart - pad).clamp(0, w - 1);
    final x1 = (bestStart + bestLen + pad).clamp(x0 + 1, w);
    final scale = image.width / w;
    final left = (x0 * scale).round();
    final cropW = ((x1 - x0) * scale).round().clamp(1, image.width - left);
    return img.copyCrop(
      image,
      x: left,
      y: 0,
      width: cropW,
      height: image.height,
    );
  }

  /// Sections as tall as 1.1x the width, each overlapping the next by 25%.
  static List<Uint8List> sliceImage(img.Image image) {
    final h = image.height;
    final w = image.width;
    if (h <= w * 1.3) return [img.encodeJpg(image, quality: 90)];
    final sliceH = (w * 1.1).round();
    final step = (sliceH * 0.75).round();
    final out = <Uint8List>[];
    for (var y = 0; y < h; y += step) {
      final bottom = (y + sliceH).clamp(0, h);
      final top = bottom - sliceH < 0 ? 0 : bottom - sliceH;
      out.add(
        img.encodeJpg(
          img.copyCrop(image, x: 0, y: top, width: w, height: bottom - top),
          quality: 90,
        ),
      );
      if (bottom >= h) break;
    }
    return out;
  }
}
