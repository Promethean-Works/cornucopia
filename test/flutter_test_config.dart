import 'dart:async';

import 'package:alchemist/alchemist.dart';

/// Golden tests use alchemist's CI goldens only: they render text with a
/// fixed font, so the images are identical on every OS and machine and a
/// golden regenerated on a Mac still passes on Linux CI. (Platform goldens
/// would add one image per OS and differ by font rasterisation.)
Future<void> testExecutable(FutureOr<void> Function() testMain) {
  return AlchemistConfig.runWithConfig(
    config: const AlchemistConfig(
      platformGoldensConfig: PlatformGoldensConfig(enabled: false),
    ),
    run: () async => testMain(),
  );
}
