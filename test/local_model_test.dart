import 'dart:convert';
import 'dart:math' as math;
import 'dart:io';

import 'package:cornucopia/features/scanner/data/device_profile.dart';
import 'package:cornucopia/features/scanner/data/local_receipt_reader.dart';
import 'package:cornucopia/features/scanner/data/model_planner.dart';
import 'package:cornucopia/features/scanner/data/photo_cleanup.dart';
import 'package:cornucopia/features/scanner/data/receipt_check.dart';
import 'package:cornucopia/features/scanner/data/receipt_ocr_service.dart';
import 'package:cornucopia/features/scanner/data/receipt_parser.dart';
import 'package:cornucopia/features/scanner/domain/receipt_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

const _gb = 1024 * 1024 * 1024;
double _sin(double x) => math.sin(x);
double _cos(double x) => math.cos(x);

DeviceProfile android({int sdk = 34, int ramGb = 12, List<String>? abis}) =>
    DeviceProfile(
      platform: 'android',
      ramBytes: (ramGb * 0.93 * _gb).round(), // MemTotal runs below marketing
      androidSdk: sdk,
      abis: abis ?? const ['arm64-v8a', 'armeabi-v7a'],
    );

void main() {
  group('model planner', () {
    final planner = ModelPlanner();
    List<String> names(DeviceProfile d) =>
        planner.viableFor(d).map((o) => o.name).toList();

    test('a flagship gets the best model, then the smaller as backup', () {
      expect(names(android(ramGb: 16)), ['Gemma 4 E4B', 'Gemma 4 E2B']);
      expect(names(android(ramGb: 8)), ['Gemma 4 E4B', 'Gemma 4 E2B']);
    });

    test('a mid-range phone gets the smaller model only', () {
      expect(names(android(ramGb: 6)), ['Gemma 4 E2B']);
    });

    test('phones that cannot hold a trustworthy model get none', () {
      expect(names(android(ramGb: 4)), isEmpty);
      expect(names(android(ramGb: 3)), isEmpty);
    });

    test('old Android, 32-bit CPUs and unknown RAM get none', () {
      expect(names(android(sdk: 29)), isEmpty);
      expect(names(android(abis: const ['armeabi-v7a'])), isEmpty);
      expect(
        names(const DeviceProfile(platform: 'android', androidSdk: 34)),
        isEmpty,
      );
      expect(names(const DeviceProfile(platform: 'other')), isEmpty);
    });
  });

  group('local receipt reader', () {
    final parser = ReceiptParser(supermarkets: const [], candidates: const []);

    Future<String> tallPhoto() async {
      final dir = Directory.systemTemp.createTempSync('reader');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/tall.jpg';
      await File(path).writeAsBytes(
        img.encodeJpg(img.Image(width: 600, height: 2400), quality: 80),
      );
      return path;
    }

    test('cuts a tall photo into overlapping sections', () async {
      final sections = await LocalReceiptReader.slicePhoto(await tallPhoto());
      expect(sections.length, greaterThan(2));
      for (final s in sections) {
        final im = img.decodeJpg(s)!;
        expect(im.width, 900); // upscaled to a size the encoder reads well
        expect(im.height, lessThanOrEqualTo(990));
      }
    });

    test('a short photo is read as one section', () async {
      final dir = Directory.systemTemp.createTempSync('reader');
      addTearDown(() => dir.deleteSync(recursive: true));
      await File('${dir.path}/a.jpg')
          .writeAsBytes(img.encodeJpg(img.Image(width: 800, height: 900)));
      expect(
        await LocalReceiptReader.slicePhoto('${dir.path}/a.jpg'),
        hasLength(1),
      );
    });

    test('merges sections: dedupes overlap, keeps store/date/last total', () async {
      var call = 0;
      final replies = [
        {
          'store': 'Continente',
          'date': '2026-11-20',
          'total': 0,
          'lines': [
            {
              'description': 'PAO FORMA',
              'quantity': 1,
              'weight_kg': 0,
              'total_price': 2.23,
            },
            {
              'description': 'MACA GALA',
              'quantity': 1,
              'weight_kg': 0.498,
              'total_price': 0.42,
            },
          ],
        },
        {
          'store': '',
          'date': '',
          'total': 0,
          'lines': [
            // repeated from the previous section's overlap
            {
              'description': 'MACA GALA',
              'quantity': 1,
              'weight_kg': 0.498,
              'total_price': 0.42,
            },
            {
              'description': 'LEITE UHT 1L',
              'quantity': 6,
              'weight_kg': 0,
              'total_price': 3.88,
            },
          ],
        },
        {
          'store': '',
          'date': '',
          'total': 259.62,
          'lines': <Map<String, Object>>[],
        },
      ];
      final reader = LocalReceiptReader(
        ask: (_, prompt) async {
          expect(prompt, contains('section ${call + 1} of'));
          return 'noise ${jsonEncode(replies[call++ % replies.length])} noise';
        },
      );
      // 3 sections: height chosen so slicing yields exactly three.
      final dir = Directory.systemTemp.createTempSync('reader');
      addTearDown(() => dir.deleteSync(recursive: true));
      await File('${dir.path}/r.jpg')
          .writeAsBytes(img.encodeJpg(img.Image(width: 500, height: 1100)));
      final sections = await LocalReceiptReader.slicePhoto('${dir.path}/r.jpg');
      expect(sections, hasLength(3));

      final r = await reader.read(
        ['${dir.path}/r.jpg'],
        parser,
        now: DateTime(2026, 12, 2),
      );
      expect(r.lines.map((l) => l.description), [
        'PAO FORMA',
        'MACA GALA',
        'LEITE UHT 1L',
      ]);
      expect(r.storeText, 'Continente');
      expect(r.date, DateTime(2026, 11, 20));
      expect(r.total, 259.62);
      final maca = r.lines[1];
      expect(maca.count, 1);
      expect(maca.packQty, closeTo(498, 0.01));
      expect(r.lines[2].count, 6);
      expect(
        r.lines.fold<double>(0, (s, l) => s + l.price),
        closeTo(6.53, 0.001),
      );
    });

    test(
      'an unreadable reply for one section does not sink the receipt',
      () async {
        final reader = LocalReceiptReader(
          ask: (_, _) async => 'sorry, I cannot read that',
        );
        final dir = Directory.systemTemp.createTempSync('reader');
        addTearDown(() => dir.deleteSync(recursive: true));
        await File('${dir.path}/r.jpg')
            .writeAsBytes(img.encodeJpg(img.Image(width: 500, height: 600)));
        final r = await reader.read(['${dir.path}/r.jpg'], parser);
        expect(r.lines, isEmpty);
      },
    );
  });

  group('safeguards', () {
    final parser = ReceiptParser(supermarkets: const [], candidates: const []);
    test('crops a photo to the bright paper strip', () {
      // dark "carpet" with a bright strip over the middle third
      final im = img.Image(width: 900, height: 1200);
      img.fill(im, color: img.ColorRgb8(90, 80, 70));
      img.fillRect(
        im,
        x1: 300,
        y1: 0,
        x2: 600,
        y2: 1199,
        color: img.ColorRgb8(235, 235, 230),
      );
      final cropped = LocalReceiptReader.cropToPaper(im);
      expect(cropped.width, lessThan(450));
      expect(cropped.width, greaterThan(300));
      expect(cropped.height, 1200);
    });

    test('leaves a photo that is all paper alone', () {
      final im = img.Image(width: 600, height: 900);
      img.fill(im, color: img.ColorRgb8(240, 240, 240));
      expect(LocalReceiptReader.cropToPaper(im).width, 600);
    });

    test('total consensus ignores totals invented by single sections', () {
      expect(
        LocalReceiptReader.consensusTotal([
          111.69,
          194.0,
          259.62,
          12.18,
          259.62,
        ]),
        259.62,
      );
      expect(LocalReceiptReader.consensusTotal([12.18, 259.62]), 259.62);
      expect(LocalReceiptReader.consensusTotal(const []), isNull);
    });

    test('placeholder stores and implausible dates are dropped', () async {
      final reader = LocalReceiptReader(
        ask: (_, _) async => jsonEncode({
          'store': 'Not visible',
          'date': '2017-11-03',
          'total': 0,
          'lines': [
            {
              'description': 'PAO',
              'quantity': 1,
              'weight_kg': 0,
              'total_price': 1.0,
            },
          ],
        }),
      );
      final dir = Directory.systemTemp.createTempSync('reader');
      addTearDown(() => dir.deleteSync(recursive: true));
      await File('${dir.path}/r.jpg')
          .writeAsBytes(img.encodeJpg(img.Image(width: 500, height: 600)));
      final r = await reader.read(
        ['${dir.path}/r.jpg'],
        parser,
        now: DateTime(2026, 12, 2),
      );
      expect(r.storeText, isNull);
      expect(r.date, isNull);
    });

    ParsedReceipt receipt(List<double> prices, double? total) => ParsedReceipt(
      lines: [
        for (final p in prices)
          ParsedLine(rawText: 'x', description: 'x', price: p),
      ],
      total: total,
    );

    test('items that add up to the total are verified', () {
      expect(
        ReceiptCheck.evaluate(receipt([100, 100, 59.62], 259.62)).kind,
        CheckKind.verified,
      );
      // a few cents of VAT rounding is fine
      expect(
        ReceiptCheck.evaluate(receipt([100, 100, 59.2], 259.62)).kind,
        CheckKind.verified,
      );
    });

    test('invented items are a mismatch (the 837 vs 259.62 case)', () {
      final c = ReceiptCheck.evaluate(receipt([300, 300, 237.2], 259.62));
      expect(c.kind, CheckKind.mismatch);
      expect(c.message, contains('837.20'));
      expect(c.message, contains('259.62'));
    });

    test('a missing total is unverified, no items is a mismatch', () {
      expect(
        ReceiptCheck.evaluate(receipt([10, 20], null)).kind,
        CheckKind.unverified,
      );
      expect(ReceiptCheck.evaluate(receipt([], 10)).kind, CheckKind.mismatch);
    });

    test('a single line bigger than the total is a mismatch', () {
      expect(
        ReceiptCheck.evaluate(receipt([300, -40], 259.62)).kind,
        CheckKind.mismatch,
      );
    });
  });

  group('row grouping on a tilted photo', () {
    // A receipt tilted ~4 degrees: right-hand columns sit lower than the left.
    List<RowPiece> tilted(double deg) {
      final t = deg * 3.141592653589793 / 180;
      final sin = _sin(t), cos = _cos(t);
      RowPiece at(String text, double x, double y, double w) => RowPiece(
        text: text,
        // rotate the level position (x, y) about the origin
        cx: x * cos - y * sin,
        cy: x * sin + y * cos,
        width: w,
        height: 30,
        baselineAngle: t,
      );
      return [
        for (var i = 0; i < 6; i++) ...[
          at('12345$i.1 PRODUCT $i', 200, 100.0 + i * 60, 360),
          at('1,000  1,59  1,59  23,0  1,96', 700, 100.0 + i * 60, 420),
        ],
      ];
    }

    test('left and right columns end up on one row', () {
      final rows = ReceiptOcrService.groupPieces(tilted(4));
      expect(rows, hasLength(6));
      for (var i = 0; i < 6; i++) {
        expect(rows[i], '12345$i.1 PRODUCT $i  1,000  1,59  1,59  23,0  1,96');
      }
    });

    test('without the tilt correction they would split (sanity)', () {
      final level = [
        for (final p in tilted(4))
          RowPiece(
            text: p.text,
            cx: p.cx,
            cy: p.cy,
            width: p.width,
            height: p.height,
          ),
      ];
      expect(ReceiptOcrService.groupPieces(level).length, greaterThan(6));
    });

    test('a level photo is unchanged', () {
      expect(ReceiptOcrService.groupPieces(tilted(0)), hasLength(6));
    });
  });

  group('printed total', () {
    test('VAT-summary rows do not hide the grand total', () {
      expect(
        ReceiptParser.pickTotal([111.69, 25.69, 259.62, 1.39, 0.18], 255.59),
        259.62,
      );
    });

    test('with no items to go by, the largest candidate wins', () {
      expect(ReceiptParser.pickTotal([111.69, 25.69, 259.62], 0), 259.62);
      expect(ReceiptParser.pickTotal(const [], 10, fallback: 3), 3);
    });

    test('parse() picks the total the items add up to', () {
      final parser = ReceiptParser(
        supermarkets: const [],
        candidates: const [],
      );
      final r = parser.parse([
        '100001.1 AAA ITEM  1,000  100,00  100,00 6,0  106,00',
        '100002.1 BBB ITEM  1,000  100,00  100,00 6,0  106,00',
        '100003.1 CCC ITEM  1,000  40,00  40,00 23,0  49,20',
        'TOTAL  23  111,69  25,69',
        'TOTAL  261,20  13  1,39',
      ]);
      expect(r.total, 261.20);
    });
  });

  group('differences shown on the review screen', () {
    test('a small shortfall is flagged but not as large', () {
      final d = TotalDifference.of(257.58, 259.62)!;
      expect(d.matches, isFalse);
      expect(d.large, isFalse);
      expect(d.delta, closeTo(2.04, 0.001));
      expect(d.message, contains('257.58'));
      expect(d.message, contains('259.62'));
      expect(d.message, contains('2.04'));
      expect(d.message, contains('not accounted for'));
    });

    test('items above the total mention a possible duplicate', () {
      final d = TotalDifference.of(300.0, 259.62)!;
      expect(d.large, isTrue);
      expect(d.message, contains('duplicated'));
    });

    test('cents of rounding still count as matching', () {
      expect(TotalDifference.of(259.58, 259.62)!.matches, isTrue);
    });

    test('no printed total, nothing to compare', () {
      expect(TotalDifference.of(100, null), isNull);
      expect(TotalDifference.of(100, 0), isNull);
    });
  });

  group('photos are not kept', () {
    test('deletes cache copies, never files elsewhere', () async {
      final cache = Directory.systemTemp.createTempSync('cache');
      final elsewhere = Directory.systemTemp.createTempSync('gallery');
      addTearDown(() {
        if (cache.existsSync()) cache.deleteSync(recursive: true);
        if (elsewhere.existsSync()) elsewhere.deleteSync(recursive: true);
      });
      final inCache = File('${cache.path}/CAP1.jpg')..writeAsBytesSync([1, 2]);
      final original = File('${elsewhere.path}/IMG_001.jpg')
        ..writeAsBytesSync([3, 4]);

      final n = await PhotoCleanup.deleteTemporary(
        [inCache.path, original.path, '${cache.path}/missing.jpg'],
        tempRoots: [cache.resolveSymbolicLinksSync()],
      );

      expect(n, 1);
      expect(inCache.existsSync(), isFalse);
      expect(original.existsSync(), isTrue); // the user's own photo stays
    });
  });
}
