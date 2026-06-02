import 'package:flutter/material.dart';

/// Central colour palette for Heaven Memorial.
/// Grief-aware palette: soft lavender, sage green, warm cream.
class AppColors {
  AppColors._();

  // ── Brand ────────────────────────────────────────────────
  static const Color primary = Color(0xFF8B7BC8); // Lavender
  static const Color primaryLight = Color(0xFFB0A3DC);
  static const Color primaryDark = Color(0xFF6A5AA0);

  // ── Backgrounds ─────────────────────────────────────────
  static const Color background = Color(0xFFFAF7F2); // Warm cream
  static const Color backgroundDark = Color(0xFF1A1A2E);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF252540);
  static const Color cardBackground = Color(0xFFF5F0EB);
  static const Color cardBackgroundDark = Color(0xFF2E2E50);

  // ── Accent ───────────────────────────────────────────────
  static const Color accent = Color(0xFFA8C5A0); // Sage green
  static const Color accentLight = Color(0xFFC8DEC4);
  static const Color accentDark = Color(0xFF7FA879);

  // ── Text ─────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF2D2D2D);
  static const Color textPrimaryDark = Color(0xFFF0EEF8);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textSecondaryDark = Color(0xFFAAAAAA);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textHintDark = Color(0xFF6B6B8A);

  // ── Semantic ─────────────────────────────────────────────
  static const Color error = Color(0xFFE57373);
  static const Color success = Color(0xFF81C784);
  static const Color warning = Color(0xFFFFB74D);
  static const Color info = Color(0xFF64B5F6);

  // ── UI Chrome ────────────────────────────────────────────
  static const Color divider = Color(0xFFEEEEEE);
  static const Color dividerDark = Color(0xFF333355);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);

  // ── Mood Scale ───────────────────────────────────────────
  static const Color moodVeryBad = Color(0xFFEF9A9A);
  static const Color moodBad = Color(0xFFFFCC80);
  static const Color moodNeutral = Color(0xFFFFF176);
  static const Color moodGood = Color(0xFFA5D6A7);
  static const Color moodVeryGood = Color(0xFF80DEEA);

  static Color moodColor(int score) {
    switch (score) {
      case 1:
        return moodVeryBad;
      case 2:
        return moodBad;
      case 3:
        return moodNeutral;
      case 4:
        return moodGood;
      case 5:
        return moodVeryGood;
      default:
        return moodNeutral;
    }
  }

  // ── Gradient ─────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFFAF7F2), Color(0xFFF0EBF8)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
