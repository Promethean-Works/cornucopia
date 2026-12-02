// Dev probe (run with `flutter run -t integration_test/ocr_probe_main.dart`).
// Stays installed, keeps the downloaded model, and re-runs the on-device
// receipt pipeline each time `go` appears in the app's external files dir.
import 'dart:io';

import 'package:cornucopia/features/scanner/data/device_profile.dart';
import 'package:cornucopia/features/scanner/data/local_model_service.dart';
import 'package:cornucopia/features/scanner/data/local_receipt_reader.dart';
import 'package:cornucopia/features/scanner/data/receipt_ocr_service.dart';
import 'package:cornucopia/features/scanner/data/receipt_parser.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text('OCR probe running')),
    ),
  );
  final dir = (await getExternalStorageDirectory())!;
  final go = File('${dir.path}/go');
  debugPrint('PROBE ready, dir=${dir.path}');
  final goMl = File('${dir.path}/go_mlkit');
  while (true) {
    if (await goMl.exists()) {
      await goMl.delete();
      try {
        await _runMlKit(dir);
      } catch (e, st) {
        debugPrint('PROBE ERROR $e\n$st');
      }
      debugPrint('PROBE DONE');
    }
    if (await go.exists()) {
      await go.delete();
      try {
        await _run(dir);
      } catch (e, st) {
        debugPrint('PROBE ERROR $e\n$st');
      }
      debugPrint('PROBE DONE');
    }
    await Future<void>.delayed(const Duration(seconds: 2));
  }
}

Future<void> _run(Directory dir) async {
  final log = <String>[];
  void out(String s) {
    debugPrint(s);
    log.add(s);
  }

  final device = await DeviceProfile.detect();
  out(
    'DEVICE ${device.platform} sdk=${device.androidSdk} ram=${((device.ramBytes ?? 0) / 1073741824).toStringAsFixed(1)}GB',
  );
  final sw = Stopwatch()..start();
  if (!await LocalModelService.isInstalled()) {
    var last = -1;
    final used = await LocalModelService.install(
      onProgress: (m, p) {
        if (p % 10 == 0 && p != last) {
          last = p;
          out('DOWNLOAD ${m.name} $p%');
        }
      },
    );
    out('INSTALLED ${used.name} in ${sw.elapsed}');
  }
  sw.reset();
  final ask = await LocalModelService.openAsker();
  out('MODEL READY in ${sw.elapsed}');

  final paths = [
    for (final n in ['1', '2', '3'])
      if (File('${dir.path}/$n.jpg').existsSync()) '${dir.path}/$n.jpg',
  ];
  out('PHOTOS ${paths.length}');
  sw.reset();
  final parser = ReceiptParser(supermarkets: const [], candidates: const []);
  final r = await LocalReceiptReader(
    ask: (jpeg, prompt) async {
      final t = Stopwatch()..start();
      final reply = await ask(jpeg, prompt);
      out(
        '--- section reply (${t.elapsed}, ${jpeg.length} B jpeg) ---\n$reply',
      );
      return reply;
    },
  ).read(paths, parser, onProgress: (d, t) => out('PROGRESS $d/$t'));
  out('READ in ${sw.elapsed}');
  out('=====PARSED=====');
  for (final l in r.lines) {
    out(
      '${l.price.toStringAsFixed(2)}  x${l.count}  ${l.packQty ?? ''}  ${l.description}',
    );
  }
  out(
    'lines=${r.lines.length} sum=${r.linesTotal.toStringAsFixed(2)} total=${r.total} date=${r.date} store=${r.storeText}',
  );
  await File('${dir.path}/result.txt').writeAsString(log.join('\n'));
}

/// Fast path: enhance (crop+upscale) -> ML Kit -> rows -> parser.
Future<void> _runMlKit(Directory dir) async {
  for (final crop in [false, true]) {
    debugPrint('MLKIT === crop=$crop ===');
    await _runMlKitOnce(dir, crop);
  }
}

Future<void> _runMlKitOnce(Directory dir, bool crop) async {
  final sw = Stopwatch()..start();
  final scratch = Directory.systemTemp.createTempSync('mlkit');
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final all = <List<String>>[];
  final parser = ReceiptParser(supermarkets: const [], candidates: const []);
  final perImage = [];
  for (final n in ['1', '2', '3']) {
    final src = '${dir.path}/$n.jpg';
    if (!File(src).existsSync()) continue;
    final png = await ReceiptOcrService.enhanceForOcr(
      src,
      '${scratch.path}/$n.png',
    );
    final rows = ReceiptOcrService.groupIntoRows(
      await recognizer.processImage(InputImage.fromFilePath(png)),
    );
    all.add(rows);
    final parsed = parser.parse(rows);
    perImage.add(parsed.lines);
    debugPrint(
      'MLKIT photo $n rows=${rows.length} lines=${parsed.lines.length} total=${parsed.total}',
    );
    debugPrint('=====ROWS $n=====\n${rows.join('\n')}');
  }
  await recognizer.close();
  final merged = ReceiptParser.dedupeAcrossImages([
    for (final l in perImage) List.from(l),
  ]);
  debugPrint('=====MERGED=====');
  var sum = 0.0;
  for (final l in merged) {
    sum += l.price;
    debugPrint('${l.price.toStringAsFixed(2)}  x${l.count}  ${l.description}');
  }
  debugPrint(
    'MLKIT merged lines=${merged.length} sum=${sum.toStringAsFixed(2)} in ${sw.elapsed}',
  );
  scratch.deleteSync(recursive: true);
}
