import 'package:material_ui/material_ui.dart';

/// "Cornucopia Fresh Market" palette.
abstract final class CornucopiaColors {
  static const canvas = Color(0xFFFAF9F6);
  static const primary = Color(0xFF1B4332);
  static const sage = Color(0xFF52B788);
  static const gold = Color(0xFFD4A373);
  static const terracotta = Color(0xFFE07A5F);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE6E2D8);
  static const ink = Color(0xFF1F2A24);
  static const mutedInk = Color(0xFF6B7068);

  /// Categorical colours used by the ledger donut (one per finance category).
  static const chart = <Color>[
    Color(0xFF3D8B6E),
    Color(0xFF8DAA85),
    terracotta,
    gold,
    Color(0xFF5C7A99),
    Color(0xFF9B5DE5),
    Color(0xFFE5A100),
    Color(0xFF8C2F39),
    Color(0xFF9A9A92),
  ];
}

abstract final class CornucopiaTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: CornucopiaColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: CornucopiaColors.primary,
      onPrimary: CornucopiaColors.canvas,
      secondary: CornucopiaColors.sage,
      onSecondary: CornucopiaColors.primary,
      secondaryContainer: const Color(0xFFD3EBDD),
      onSecondaryContainer: CornucopiaColors.primary,
      tertiary: CornucopiaColors.gold,
      onTertiary: CornucopiaColors.primary,
      error: CornucopiaColors.terracotta,
      onError: Colors.white,
      surface: CornucopiaColors.canvas,
      onSurface: CornucopiaColors.ink,
      outlineVariant: CornucopiaColors.border,
    );

    final shape16 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: CornucopiaColors.border),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: _withHeadingFont(ThemeData(brightness: Brightness.light).textTheme),
      scaffoldBackgroundColor: CornucopiaColors.canvas,
      cardTheme: CardThemeData(
        color: CornucopiaColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape16,
        clipBehavior: Clip.antiAlias,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: CornucopiaColors.primary,
        foregroundColor: CornucopiaColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFFF3F1EA),
        indicatorColor: scheme.secondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? CornucopiaColors.primary
                : CornucopiaColors.mutedInk,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: const BorderSide(color: CornucopiaColors.border),
        selectedColor: CornucopiaColors.primary,
        backgroundColor: Colors.transparent,
        labelStyle: const TextStyle(color: CornucopiaColors.ink),
        secondaryLabelStyle: const TextStyle(color: CornucopiaColors.canvas),
        checkmarkColor: CornucopiaColors.canvas,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CornucopiaColors.primary,
          foregroundColor: CornucopiaColors.canvas,
          minimumSize: const Size(0, 52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CornucopiaColors.primary,
          side: const BorderSide(color: CornucopiaColors.primary, width: 1.5),
          shape: const StadiumBorder(),
          minimumSize: const Size(0, 44),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: CornucopiaColors.primary,
        foregroundColor: CornucopiaColors.canvas,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CornucopiaColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CornucopiaColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: CornucopiaColors.border,
        space: 1,
        thickness: 1,
      ),
      checkboxTheme: CheckboxThemeData(
        side: const BorderSide(color: CornucopiaColors.mutedInk, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: CornucopiaColors.canvas,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}

/// Headings use the shared Promethean Works serif; body text stays default.
TextTheme _withHeadingFont(TextTheme t) {
  TextStyle? h(TextStyle? x) =>
      x?.copyWith(fontFamily: 'LibreBaskerville', fontWeight: FontWeight.w700);
  return t.copyWith(
    displayLarge: h(t.displayLarge),
    displayMedium: h(t.displayMedium),
    displaySmall: h(t.displaySmall),
    headlineLarge: h(t.headlineLarge),
    headlineMedium: h(t.headlineMedium),
    headlineSmall: h(t.headlineSmall),
    titleLarge: h(t.titleLarge),
  );
}
