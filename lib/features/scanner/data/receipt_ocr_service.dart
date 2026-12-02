import 'dart:io';
import 'dart:math' as math;
import 'dart:isolate';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

import '../../../core/database/app_database.dart';
import '../domain/receipt_models.dart';
import 'receipt_check.dart';
import 'receipt_parser.dart';
import 'local_model_service.dart';
import 'local_receipt_reader.dart';

/// On-device receipt OCR (ML Kit, Latin script) feeding [ReceiptParser].
class ReceiptOcrService {
  ReceiptOcrService(this._db, {this.useLocalModel = false});
  final AppDatabase _db;

  /// Read with the on-device vision model when it is installed. Off by default:
  /// it takes minutes per receipt, so it is an explicit opt-in.
  final bool useLocalModel;

  /// Scans one or more photos of the same receipt and combines them into a
  /// single [ParsedReceipt], dropping rows repeated across overlapping photos.
  ///
  /// When the on-device vision model is installed it reads the photos; if that
  /// fails, or finds nothing, ML Kit OCR plus the heuristic parser is used and
  /// the receipt carries a notice.
  Future<ParsedReceipt> scanImages(
    List<String> imagePaths, {
    void Function(int done, int total)? onProgress,
  }) async {
    String? notice;
    if (useLocalModel && await _modelReady()) {
      try {
        final ask = await LocalModelService.openAsker();
        final parsed = await LocalReceiptReader(ask: ask)
            .read(imagePaths, await _parser(), onProgress: onProgress);
        final check = ReceiptCheck.evaluate(parsed);
        switch (check.kind) {
          case CheckKind.verified:
            return parsed;
          case CheckKind.unverified:
            return _withNotice(parsed, check.message);
          case CheckKind.mismatch:
            notice =
                'The on-device model did not read this receipt reliably '
                '(${check.message}) so basic OCR was used.';
        }
      } catch (e) {
        notice = 'The on-device model failed ($e); used basic OCR.';
      }
    }
    final result = await _scanOnDevice(imagePaths);
    return notice == null ? result : _withNotice(result, notice);
  }

  static ParsedReceipt _withNotice(ParsedReceipt r, String notice) =>
      ParsedReceipt(
        lines: r.lines,
        storeText: r.storeText,
        supermarket: r.supermarket,
        date: r.date,
        total: r.total,
        rawText: r.rawText,
        notice: notice,
      );

  Future<bool> _modelReady() async {
    try {
      return await LocalModelService.isInstalled();
    } catch (_) {
      return false;
    }
  }

  Future<ParsedReceipt> _scanOnDevice(List<String> imagePaths) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final perImage = <List<ParsedLine>>[];
      String? storeText;
      Supermarket? supermarket;
      DateTime? date;
      final candidates = <double>[];
      String rawText = '';

      final scratch = Directory.systemTemp.createTempSync('cornucopia_ocr');
      try {
        for (var i = 0; i < imagePaths.length; i++) {
          // Pixel work stays off the UI isolate so the busy overlay keeps
          // animating while a photo is decoded and re-encoded.
          final sw = Stopwatch()..start();
          final readable = await Isolate.run(
            () => enhanceForOcr(imagePaths[i], '${scratch.path}/$i.png'),
          );
          if (kDebugMode) {
            final bytes = File(imagePaths[i]).readAsBytesSync();
            final dims = img.JpegDecoder().startDecode(bytes);
            debugPrint(
              'OCRPHOTO ${dims?.width}x${dims?.height} ${bytes.length}B '
              'enhance=${sw.elapsedMilliseconds}ms',
            );
          }
          final result = await recognizer.processImage(
            InputImage.fromFilePath(readable),
          );
          final parsed = await parseLines(groupIntoRows(result));
          perImage.add(parsed.lines);
          storeText ??= parsed.storeText;
          supermarket ??= parsed.supermarket;
          date ??= parsed.date;
          candidates.addAll(parsed.totalCandidates);
          rawText += '${parsed.rawText}\n';
        }
      } finally {
        scratch.deleteSync(recursive: true);
      }

      final merged = ReceiptParser.dedupeAcrossImages(perImage);
      return ParsedReceipt(
        lines: merged,
        storeText: storeText,
        supermarket: supermarket,
        date: date,
        total: ReceiptParser.pickTotal(
          candidates,
          merged.fold<double>(0, (s, l) => s + l.price),
        ),
        totalCandidates: candidates,
        rawText: rawText,
      );
    } finally {
      await recognizer.close();
    }
  }

  /// ML Kit reads far more text off a photo that is upright, big enough and
  /// high-contrast. Writes a preprocessed PNG to [outPath] and returns it; falls
  /// back to [imagePath] when the bytes cannot be decoded.
  static Future<String> enhanceForOcr(
    String imagePath,
    String outPath, {
    bool crop = true,
  }) async {
    final source = await img.decodeImageFile(imagePath);
    if (source == null) return imagePath;

    var image =
        source.exif.imageIfd.hasOrientation &&
            source.exif.imageIfd.orientation != 1
        ? img.bakeOrientation(source)
        : source;

    // Receipts lie on tables: drop the surroundings so the paper fills the
    // frame and its text gets more pixels.
    if (crop) image = LocalReceiptReader.cropToPaper(image);

    // Bring the width into [_minWidth]..[_maxWidth]: small photos are upscaled
    // so glyphs are tens of pixels tall, huge ones downscaled so the encode
    // stays fast and the file small.
    final target = image.width.clamp(_minWidth, _maxWidth).toInt();
    if (target != image.width) {
      image = img.copyResize(
        image,
        width: target,
        interpolation: img.Interpolation.average,
      );
    }

    image = img.normalize(img.grayscale(image), min: 0, max: 255);
    await img.encodePngFile(outPath, image);
    return outPath;
  }

  /// Lower bound for readable glyph height, in pixels.
  static const _minWidth = 1000;

  /// Upper bound, so a 12 MP photo does not cost seconds to encode.
  static const _maxWidth = 2000;

  Future<ReceiptParser> _parser() async {
    final stores = await _db.allSupermarkets();
    final items = await _db.select(_db.items).get();
    final aliases = await _db.select(_db.receiptAliases).get();
    return ReceiptParser(
      supermarkets: stores,
      candidates: [
        for (final a in aliases) MatchCandidate(a.alias, a.itemId),
        for (final i in items) MatchCandidate(i.name, i.id),
      ],
    );
  }

  Future<ParsedReceipt> parseLines(List<String> lines) async =>
      (await _parser()).parse(lines);

  /// Remembers that [rawText] on a receipt means [itemId] for next time.
  Future<void> learnAlias(String rawText, int itemId) async {
    final key = ReceiptParser.normalize(rawText);
    if (key.isEmpty) return;
    await _db
        .into(_db.receiptAliases)
        .insertOnConflictUpdate(
          ReceiptAliasesCompanion.insert(alias: key, itemId: itemId),
        );
  }

  /// ML Kit may emit a product name and its price as separate lines/blocks.
  /// Re-assembles visual rows by clustering lines on their vertical centre,
  /// after undoing the tilt of the photo (a receipt shot at a slight angle puts
  /// the right-hand price columns lower than the product name beside them).
  static List<String> groupIntoRows(RecognizedText text) {
    final pieces = <RowPiece>[];
    for (final block in text.blocks) {
      for (final l in block.lines) {
        final c = l.boundingBox.center;
        final pts = l.cornerPoints;
        double? theta;
        if (pts.length >= 2) {
          final dx = (pts[1].x - pts[0].x).toDouble();
          final dy = (pts[1].y - pts[0].y).toDouble();
          if (dx > 0) theta = math.atan2(dy, dx);
        }
        pieces.add(
          RowPiece(
            text: l.text,
            cx: c.dx,
            cy: c.dy,
            width: l.boundingBox.width,
            height: l.boundingBox.height,
            baselineAngle: theta,
          ),
        );
      }
    }
    return groupPieces(pieces);
  }

  /// Pure row clustering behind [groupIntoRows].
  static List<String> groupPieces(List<RowPiece> pieces) {
    if (pieces.isEmpty) return const [];

    // Page tilt: median baseline angle of the wide lines (short ones, such as
    // single numbers, give noisy angles).
    final angles = [
      for (final p in pieces)
        if (p.baselineAngle != null && p.width > p.height * 2) p.baselineAngle!,
    ]..sort();
    final theta = angles.isEmpty ? 0.0 : angles[angles.length ~/ 2];
    final cosT = math.cos(theta), sinT = math.sin(theta);

    final placed = [
      for (final p in pieces)
        (piece: p, x: p.cx * cosT + p.cy * sinT, y: -p.cx * sinT + p.cy * cosT),
    ]..sort((a, b) => a.y.compareTo(b.y));

    final avgHeight =
        placed.map((e) => e.piece.height).reduce((a, b) => a + b) /
        placed.length;

    final rows = <List<({RowPiece piece, double x, double y})>>[];
    for (final item in placed) {
      if (rows.isNotEmpty) {
        final rowY =
            rows.last.map((e) => e.y).reduce((a, b) => a + b) /
            rows.last.length;
        if ((item.y - rowY).abs() < avgHeight * 0.6) {
          rows.last.add(item);
          continue;
        }
      }
      rows.add([item]);
    }
    return [
      for (final row in rows)
        (row..sort((a, b) => a.x.compareTo(b.x)))
            .map((e) => e.piece.text)
            .join('  '),
    ];
  }
}

/// One recognised line of text with where it sits in the photo.
class RowPiece {
  const RowPiece({
    required this.text,
    required this.cx,
    required this.cy,
    required this.width,
    required this.height,
    this.baselineAngle,
  });

  final String text;
  final double cx, cy, width, height;

  /// Direction of the text baseline in radians (0 = level), when known.
  final double? baselineAngle;
}
