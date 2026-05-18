import 'package:flutter/material.dart';

class AppTheme {
  // ── Spacing ──────────────────────────────────────────────────────────────────
  static const double paddingTiny = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMediumSmall = 12.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingHuge = 32.0;

  // ── iMat color tokens (matching React design exactly) ─────────────────────
  static const Color header    = Color(0xFF1B4F7C);
  static const Color categoryCard = Color(0xFF3a749c);
  static const Color sidebar   = Color(0xFFD6E8F5);
  static const Color sidebarAct = Colors.white;
  static const Color sidebarHov = Color(0xFFBFD9EE);
  static const Color bg        = Color(0xFFF5F0E8);
  static const Color card      = Color(0xFFFDFAF4);
  static const Color border    = Color(0xFFD4C9B5);
  static const Color textPrimary = Color(0xFF1C1C2E);
  static const Color textMuted = Color(0xFF5A5A6E);
  static const Color textFaint = Color(0xFF9A98B0);
  static const Color green     = Color(0xFF3A7D55);
  static const Color greenHov  = Color(0xFF2D6142);
  static const Color rose      = Color(0xFFC8304E);
  static const Color roseLight = Color(0xFFFDEAEE);
  static const Color yellow    = Color(0xFFE6A820);

  // ── Material ColorScheme ──────────────────────────────────────────────────
  static ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: header,
    brightness: Brightness.light,
    primary: header,
    surface: card,
  );

  // ── Text styles ────────────────────────────────────────────────────────────
  static const TextStyle logoStyle = TextStyle(
    fontFamily: 'Georgia',
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: -0.5,
  );
}
