import 'package:flutter/material.dart';

/// BestKundli × Astrotalk inspired Warm Temple Ivory & Saffron-Gold Light Theme (default)
/// plus optional Celestial Midnight Dark Theme.
class AstroVedaTheme {
  const AstroVedaTheme._();

  static const Color templeCrimson = Color(0xFFB91C1C);
  static const Color saffronGold = Color(0xFFEAB308);
  static const Color celestialGold = Color(0xFFD97706);
  static const Color warmGoldSoft = Color(0xFFFEF3C7);
  static const Color antiqueAmber = Color(0xFFB45309);
  static const Color royalIndigo = Color(0xFF5B21B6);
  static const Color mysticViolet = Color(0xFF7C3AED);
  static const Color cosmicRose = Color(0xFFDB2777);
  static const Color cosmicCyan = Color(0xFF0284C7);
  static const Color emeraldAura = Color(0xFF15803D);

  static const Color warmCanvas = Color(0xFFF6F3EC);
  static const Color cardBorderLight = Color(0xFFE6DFD3);
  static const Color charcoalInk = Color(0xFF18181B);
  static const Color mutedSlate = Color(0xFF64748B);

  static const Color midnightVoid = Color(0xFF090B1A);
  static const Color midnightRail = Color(0xFF0E1126);
  static const Color obsidianCard = Color(0xFF131733);
  static const Color obsidianElevated = Color(0xFF1B2145);

  static TextStyle serifDisplay(
    BuildContext context, {
    double size = 24,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double letterSpacing = -0.3,
    double height = 1.2,
  }) {
    final base = Theme.of(context).colorScheme.onSurface;
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: const ['Times New Roman', 'serif'],
      fontSize: size,
      fontWeight: weight,
      color: color ?? base,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: templeCrimson,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFFEE2E2),
      onPrimaryContainer: Color(0xFF7F1D1D),
      secondary: celestialGold,
      onSecondary: Color(0xFF1C1302),
      secondaryContainer: Color(0xFFFEF3C7),
      onSecondaryContainer: Color(0xFF78350F),
      tertiary: royalIndigo,
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFEDE9FE),
      onTertiaryContainer: Color(0xFF3B0764),
      error: Color(0xFFDC2626),
      onError: Colors.white,
      surface: warmCanvas,
      onSurface: charcoalInk,
      surfaceContainerHighest: Color(0xFFEDE8DF),
      surfaceContainerLowest: Color(0xFFFAF8F4),
      onSurfaceVariant: mutedSlate,
      outline: Color(0xFFD6CEC0),
      outlineVariant: cardBorderLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: warmCanvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: charcoalInk,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFEF3C7),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final sel = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: sel ? FontWeight.w800 : FontWeight.w500,
            color: sel ? templeCrimson : mutedSlate,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final sel = states.contains(WidgetState.selected);
          return IconThemeData(
            color: sel ? templeCrimson : mutedSlate,
            size: 22,
          );
        }),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: cardBorderLight, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: templeCrimson, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFFFEE2E2),
        side: const BorderSide(color: cardBorderLight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: const BorderSide(color: cardBorderLight),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: cardBorderLight,
        thickness: 1,
      ),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFF6C15A),
      onPrimary: Color(0xFF1D1303),
      primaryContainer: Color(0xFF33260C),
      onPrimaryContainer: Color(0xFFFEF3C7),
      secondary: Color(0xFFA78BFA),
      onSecondary: Color(0xFF100B26),
      secondaryContainer: Color(0xFF231F4E),
      onSecondaryContainer: Color(0xFFEDE9FE),
      tertiary: Color(0xFF38BDF8),
      onTertiary: Color(0xFF052031),
      tertiaryContainer: Color(0xFF0D2E47),
      onTertiaryContainer: Color(0xFFE0F2FE),
      error: Color(0xFFFB7185),
      onError: Color(0xFF3B0812),
      surface: midnightVoid,
      onSurface: Color(0xFFF8FAFC),
      surfaceContainerHighest: obsidianElevated,
      surfaceContainerLowest: obsidianCard,
      onSurfaceVariant: Color(0xFFA8B4D0),
      outline: Color(0xFF363E68),
      outlineVariant: Color(0xFF1F2547),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: midnightVoid,
      appBarTheme: const AppBarTheme(
        backgroundColor: midnightRail,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: obsidianCard,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0x2AF6C15A)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: obsidianElevated,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
