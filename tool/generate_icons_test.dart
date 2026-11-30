// Renders the launcher-icon PNGs from the CornucopiaLogo painter:
//   flutter test tool/generate_icons_test.dart --update-goldens
// Then: dart run flutter_launcher_icons
import 'package:cornucopia/core/widgets/cornucopia_logo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const variants = {
    'icon': CornucopiaLogo(size: 1024),
    'icon_full': CornucopiaLogo(size: 1024, rounded: false),
    'icon_foreground': CornucopiaLogo(size: 1024, background: false, markScale: 0.62),
  };
  for (final e in variants.entries) {
    testWidgets('render ${e.key}', (tester) async {
      tester.view.physicalSize = const Size(1024, 1024);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: RepaintBoundary(child: e.value)),
      ));
      await expectLater(find.byType(RepaintBoundary).last, matchesGoldenFile('../assets/icon/${e.key}.png'));
    });
  }
}
