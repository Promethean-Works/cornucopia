import 'package:alchemist/alchemist.dart';
import 'package:cornucopia/core/theme/cornucopia_theme.dart';
import 'package:cornucopia/core/widgets/cornucopia_logo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The logo is drawn by hand (a `CustomPainter`), so a golden is the only way
/// to notice an accidental change to its geometry. After an intended redesign,
/// regenerate with `flutter test --update-goldens test/golden`.
void main() {
  group('CornucopiaLogo', () {
    goldenTest(
      'renders every variant',
      fileName: 'cornucopia_logo',
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          GoldenTestScenario(
            name: 'default tile',
            child: const CornucopiaLogo(size: 160),
          ),
          GoldenTestScenario(
            name: 'full-bleed square (iOS)',
            child: const CornucopiaLogo(size: 160, rounded: false),
          ),
          GoldenTestScenario(
            name: 'mark only',
            child: ColoredBox(
              color: CornucopiaColors.ink,
              child: const CornucopiaLogo(size: 160, background: false),
            ),
          ),
          GoldenTestScenario(
            name: 'adaptive foreground',
            child: ColoredBox(
              color: CornucopiaColors.primary,
              child: const CornucopiaLogo(
                size: 160,
                background: false,
                markScale: 0.62,
              ),
            ),
          ),
        ],
      ),
    );
  });
}
