// On-device check: picks a model for this phone, reads receipt photos with it
// and prints rows + timings. Photos are pushed to the app's external files dir.
import 'dart:io';

import 'package:cornucopia/features/scanner/data/device_profile.dart';
import 'package:cornucopia/features/scanner/data/local_model_service.dart';
import 'package:cornucopia/features/scanner/data/local_receipt_reader.dart';
import 'package:cornucopia/features/scanner/data/receipt_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('local vision model reads the receipt', (tester) async {
    final log = <String>[];
    void out(String s) {
      // ignore: avoid_print
      print(s);
      log.add(s);
    }

    final device = await DeviceProfile.detect();
    out(
      'DEVICE ${device.platform} sdk=${device.androidSdk} '
      'ram=${((device.ramBytes ?? 0) / 1073741824).toStringAsFixed(1)}GB abis=${device.abis}',
    );
    final viable = await LocalModelService.viableModels();
    out(
      'VIABLE ${viable.map((o) => '${o.name} (${(o.downloadBytes / 1e9).toStringAsFixed(1)}GB)').toList()}',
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
    out('MODEL LOADED in ${sw.elapsed}');

    final dir = (await getExternalStorageDirectory())!;
    final paths = [
      for (final n in ['1', '2', '3']) '${dir.path}/$n.jpg',
    ];
    sw.reset();
    final parser = ReceiptParser(supermarkets: const [], candidates: const []);
    final r = await LocalReceiptReader(
      ask: (jpeg, prompt) async {
        final t = Stopwatch()..start();
        final reply = await ask(jpeg, prompt);
        out('--- section reply (${t.elapsed}) ---\n$reply');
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
      'lines=${r.lines.length} sum=${r.linesTotal.toStringAsFixed(2)} '
      'total=${r.total} date=${r.date} store=${r.storeText}',
    );
    await File('${dir.path}/result.txt').writeAsString(log.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 60)));
}
