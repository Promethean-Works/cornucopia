import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Golden tests use alchemist's CI goldens only: they render text with a
/// fixed font, so the images are identical on every OS and machine and a
/// golden regenerated on a Mac still passes on Linux CI. (Platform goldens
/// would add one image per OS and differ by font rasterisation.)
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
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
  await (FontLoader('LibreBaskerville')
        ..addFont(file.readAsBytes().then((b) => ByteData.view(b.buffer))))
      .load();
}
