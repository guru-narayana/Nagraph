/// Nagraph – Core Theme
///
/// Design tokens for the entire application.
/// Pure black background, warm amber accents, frosted glass surfaces.
/// Inspired by Apple Human Interface Guidelines – dark mode first.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NagraphTheme {
  NagraphTheme._();

  // ── Palette ──────────────────────────────────────────────────────────
  static const Color background = Color(0xFF000000);   // Pure black
  static const Color surface = Color(0xFF0F0F0F);       // Slightly lifted surface
  static const Color surfaceElevated = Color(0xFF1A1A1A);
  static const Color surfaceGlass = Color(0x1AFFFFFF);  // Frosted glass overlay

  // Warm amber / gold accent – evokes warmth of memories
  static const Color accent = Color(0xFFFFB347);        // Warm amber
  static const Color accentMuted = Color(0x33FFB347);   // 20% amber for chips
  static const Color accentGlow = Color(0x1AFFB347);    // Subtle glow

  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFF8C8C8C);
  static const Color textMuted = Color(0xFF4A4A4A);

  static const Color border = Color(0xFF1F1F1F);
  static const Color divider = Color(0xFF2A2A2A);

  // Emotion colors – soft pastels on dark
  static const Color emotionHappy = Color(0xFFFFD580);
  static const Color emotionCalm = Color(0xFF7EC8E3);
  static const Color emotionProud = Color(0xFFB39DDB);
  static const Color emotionExcited = Color(0xFFFF8A65);
  static const Color emotionNostalgic = Color(0xFFA5D6A7);
  static const Color emotionAnxious = Color(0xFFEF9A9A);

  // ── Typography ────────────────────────────────────────────────────────
  static TextTheme get _textTheme => GoogleFonts.dmSansTextTheme(
    const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32, fontWeight: FontWeight.w300, letterSpacing: -0.5, color: textPrimary),
      displayMedium: TextStyle(
        fontSize: 26, fontWeight: FontWeight.w400, letterSpacing: -0.3, color: textPrimary),
      headlineLarge: TextStyle(
        fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.2, color: textPrimary),
      headlineMedium: TextStyle(
        fontSize: 18, fontWeight: FontWeight.w500, color: textPrimary),
      titleLarge: TextStyle(
        fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary),
      titleMedium: TextStyle(
        fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary),
      bodyLarge: TextStyle(
        fontSize: 15, fontWeight: FontWeight.w400, height: 1.6, color: textPrimary),
      bodyMedium: TextStyle(
        fontSize: 13, fontWeight: FontWeight.w400, height: 1.5, color: textSecondary),
      bodySmall: TextStyle(
        fontSize: 11, fontWeight: FontWeight.w400, color: textMuted),
      labelLarge: TextStyle(
        fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.3, color: textPrimary),
    ),
  );

  // ── Theme Data ────────────────────────────────────────────────────────
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      secondary: accent,
      surface: surface,
      onSurface: textPrimary,
      onPrimary: background,
      outline: border,
    ),
    textTheme: _textTheme,
    iconTheme: const IconThemeData(color: textSecondary, size: 22),
    dividerTheme: const DividerThemeData(color: divider, thickness: 0.5),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.dmSans(
        fontSize: 17, fontWeight: FontWeight.w600, color: textPrimary),
      iconTheme: const IconThemeData(color: textPrimary),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xCC000000),
      selectedItemColor: accent,
      unselectedItemColor: textMuted,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceElevated,
      hintStyle: const TextStyle(color: textMuted, fontSize: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: border, width: 0.5),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: background,
      elevation: 0,
      shape: CircleBorder(),
    ),
  );

  // ── Helpers ───────────────────────────────────────────────────────────
  /// Map an emotion string to its display color.
  static Color emotionColor(String? emotion) {
    switch (emotion?.toLowerCase()) {
      case 'happy':    return emotionHappy;
      case 'calm':     return emotionCalm;
      case 'proud':    return emotionProud;
      case 'excited':  return emotionExcited;
      case 'nostalgic': return emotionNostalgic;
      case 'anxious':  return emotionAnxious;
      default:         return accentMuted;
    }
  }
}
