import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Golden tests use alchemist's CI goldens only: they render text with a
/// fixed font, so the images are identical on every OS and machine and a
/// golden regenerated on a Mac still passes on Linux CI. (Platform goldens
/// would add one image per OS and differ by font rasterisation.)
///
/// Vector anti-aliasing still differs slightly between macOS and Linux
/// (~0.4% of pixels for the logo), so the comparison allows a small drift.
/// A real change to the geometry moves far more than that.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final current = goldenFileComparator;
  if (current is LocalFileComparator) {
    goldenFileComparator = _TolerantComparator(
      current.basedir.resolve('x.dart'),
    );
  }
  await _loadHeadingFont();
  return AlchemistConfig.runWithConfig(
    config: const AlchemistConfig(
      platformGoldensConfig: PlatformGoldensConfig(enabled: false),
    ),
    run: () async => testMain(),
  );
}

/// Bundled assets are not registered under `flutter test`; load the shared
/// heading font by hand so goldens show real text instead of boxes.
Future<void> _loadHeadingFont() async {
  final file = File('assets/fonts/LibreBaskerville.ttf');
  if (!file.existsSync()) return;
  await (FontLoader(
    'LibreBaskerville',
  )..addFont(file.readAsBytes().then((b) => ByteData.view(b.buffer)))).load();
}

/// Passes a golden when at most [tolerance] of its pixels differ.
class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  static const tolerance = 0.01;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
