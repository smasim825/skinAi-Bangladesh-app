import 'package:flutter/material.dart';

/// SkinAI Bangladesh theme matching the split-frontend design tokens:
/// Deep emerald-teal (#0E7C6B), soft mint (#ECFDF5), crisp white cards (#FFFFFF),
/// and clean zinc borders (#E4E4E7).
class AppTheme {
  const AppTheme._();

  static const Color primaryTeal = Color(0xFF0E7C6B);
  static const Color primaryTealDark = Color(0xFF095C4F);
  static const Color primaryBlue = Color(0xFF1A659E);
  static const Color softTealBg = Color(0xFFECFDF5);
  static const Color scaffoldBg = Color(0xFFFAFAFA);
  static const Color surfaceAlt = Color(0xFFF4F4F5);
  static const Color cardBg = Colors.white;
  static const Color textPrimary = Color(0xFF09090B);
  static const Color textSecondary = Color(0xFF71717A);
  static const Color borderLight = Color(0xFFE4E4E7);

  // Triage tier colors
  static const Color tierHealthy = Color(0xFF05603A);
  static const Color tierNonUrgent = Color(0xFF0E7C6B);
  static const Color tierRoutine = Color(0xFF8A5A00);
  static const Color tierUrgent = Color(0xFFB42318);

  static Color colorForTier(int tier) {
    switch (tier) {
      case 0:
        return tierHealthy;
      case 1:
        return tierNonUrgent;
      case 2:
        return tierRoutine;
      case 3:
      default:
        return tierUrgent;
    }
  }

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryTeal,
      primary: primaryTeal,
      secondary: primaryTealDark,
      surface: cardBg,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderLight, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryTeal,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryTeal,
          side: const BorderSide(color: borderLight, width: 1.2),
          backgroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryTeal, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: softTealBg,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primaryTeal : textSecondary,
          );
        }),
      ),
    );
  }
}
