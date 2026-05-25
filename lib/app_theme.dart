import 'package:flutter/material.dart';

class AppTheme {
  // ── iMat color tokens (matching React design) ─────────────────────────────
  static const Color header = Color(0xFF1B4F7C);
  static const Color sidebar = Color(0xFFD6E8F5);
  static const Color sidebarAct = Colors.white;
  static const Color bg = Color(0xFFF5F0E8);
  static const Color card = Color(0xFFFDFAF4);
  static const Color border = Color(0xFFD4C9B5);
  static const Color textPrimary = Color(0xFF1C1C2E);
  static const Color textMuted = Color(0xFF5A5A6E);
  static const Color textFaint = Color(0xFF9A98B0);
  static const Color green = Color(0xFF3A7D55);
  static const Color rose = Color(0xFFC8304E);
  static const Color roseLight = Color(0xFFFDEAEE);
  static const Color yellow = Color(0xFFE6A820);

  static ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: header,
    brightness: Brightness.light,
    primary: header,
    surface: card,
  );
}