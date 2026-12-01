import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../core/database/app_database.dart';
import '../domain/receipt_models.dart';
import 'receipt_parser.dart';

/// On-device receipt OCR (ML Kit, Latin script) feeding [ReceiptParser].
class ReceiptOcrService {
  ReceiptOcrService(this._db);
  final AppDatabase _db;

  Future<ParsedReceipt> scanImage(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(imagePath),
      );
      return await parseLines(groupIntoRows(result));
    } finally {
      await recognizer.close();
    }
  }

  /// Scans multiple images and combines results into a single ParsedReceipt.
  Future<ParsedReceipt> scanImages(List<String> imagePaths) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final allLines = <ParsedLine>[];
      String? storeText;
      Supermarket? supermarket;
      DateTime? date;
      double? total;
      String rawText = '';

      for (final imagePath in imagePaths) {
        final result = await recognizer.processImage(
          InputImage.fromFilePath(imagePath),
        );
        final parsed = await parseLines(groupIntoRows(result));
        allLines.addAll(parsed.lines);
        storeText ??= parsed.storeText;
        supermarket ??= parsed.supermarket;
        date ??= parsed.date;
        total ??= parsed.total;
        rawText += parsed.rawText + '\n';
      }

      return ParsedReceipt(
        lines: allLines,
        storeText: storeText,
        supermarket: supermarket,
        date: date,
        total: total,
        rawText: rawText,
      );
    } finally {
      await recognizer.close();
    }
  }

  Future<ParsedReceipt> parseLines(List<String> lines) async {
    final stores = await _db.allSupermarkets();
    final items = await _db.select(_db.items).get();
    final aliases = await _db.select(_db.receiptAliases).get();
    final parser = ReceiptParser(
      supermarkets: stores,
      candidates: [
        for (final a in aliases) MatchCandidate(a.alias, a.itemId),
        for (final i in items) MatchCandidate(i.name, i.id),
      ],
    );
    return parser.parse(lines);
  }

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
  /// Re-assembles visual rows by clustering lines on their vertical centre.
  static List<String> groupIntoRows(RecognizedText text) {
    final all = <TextLine>[for (final b in text.blocks) ...b.lines];
    if (all.isEmpty) return const [];
    all.sort(
      (a, b) => a.boundingBox.center.dy.compareTo(b.boundingBox.center.dy),
    );
    final avgHeight =
        all.map((l) => l.boundingBox.height).reduce((a, b) => a + b) /
        all.length;

    final rows = <List<TextLine>>[];
    for (final line in all) {
      if (rows.isNotEmpty) {
        final rowY =
            rows.last
                .map((l) => l.boundingBox.center.dy)
                .reduce((a, b) => a + b) /
            rows.last.length;
        if ((line.boundingBox.center.dy - rowY).abs() < avgHeight * 0.6) {
          rows.last.add(line);
          continue;
        }
      }
      rows.add([line]);
    }
    return [
      for (final row in rows)
        (row..sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left)))
            .map((l) => l.text)
            .join('  '),
    ];
  }
}
