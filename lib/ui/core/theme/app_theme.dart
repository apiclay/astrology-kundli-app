import 'package:flutter/material.dart';

/// Flagship Celestial Midnight & Antique Gold (dark default) and
/// Cosmic Ivory & Temple Gold (light) themes for AstroVeda.
class AstroVedaTheme {
  const AstroVedaTheme._();

  static const Color celestialGold = Color(0xFFFBBF24);
  static const Color antiqueAmber = Color(0xFFD97706);
  static const Color royalIndigo = Color(0xFF6366F1);
  static const Color cosmicCyan = Color(0xFF38BDF8);
  static const Color midnightVoid = Color(0xFF080B1C);
  static const Color obsidianCard = Color(0xFF111632);
  static const Color obsidianElevated = Color(0xFF192045);
  static const Color cosmicIvory = Color(0xFFFAF7F0);

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: celestialGold,
      onPrimary: Color(0xFF1E1402),
      primaryContainer: Color(0xFF3B2B0A),
      onPrimaryContainer: Color(0xFFFEF3C7),
      secondary: Color(0xFF818CF8),
      onSecondary: Color(0xFF0C1026),
      secondaryContainer: Color(0xFF25285C),
      onSecondaryContainer: Color(0xFFE0E7FF),
      tertiary: cosmicCyan,
      onTertiary: Color(0xFF052233),
      tertiaryContainer: Color(0xFF0E3552),
      onTertiaryContainer: Color(0xFFE0F2FE),
      error: Color(0xFFF87171),
      onError: Color(0xFF3B0808),
      surface: midnightVoid,
      onSurface: Color(0xFFF8FAFC),
      surfaceContainerHighest: obsidianElevated,
      onSurfaceVariant: Color(0xFFB4C0D8),
      outline: Color(0xFF3A4370),
      outlineVariant: Color(0xFF252D54),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: midnightVoid,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0B0F26),
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Color(0xFF0B0F26),
        indicatorColor: Color(0xFF2B2418),
        selectedIconTheme: IconThemeData(color: celestialGold),
        selectedLabelTextStyle: TextStyle(
          color: celestialGold,
          fontWeight: FontWeight.w700,
        ),
        unselectedIconTheme: IconThemeData(color: Color(0xFF94A3B8)),
        unselectedLabelTextStyle: TextStyle(color: Color(0xFFCBD5E1)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: obsidianCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(
            color: Color(0x45FBBF24),
            width: 1.1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: obsidianCard,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0x40FBBF24)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0x38818CF8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: celestialGold, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: obsidianElevated,
        selectedColor: const Color(0xFF3B2B0A),
        side: const BorderSide(color: Color(0x40FBBF24)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF1F274B),
        thickness: 1,
      ),
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: royalIndigo,
      primary: const Color(0xFF3730A3),
      secondary: antiqueAmber,
      brightness: Brightness.light,
      surface: cosmicIvory,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: cosmicIvory,
      appBarTheme: const AppBarTheme(
        backgroundColor: cosmicIvory,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: antiqueAmber.withValues(alpha: 0.25)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
