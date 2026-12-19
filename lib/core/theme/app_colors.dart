import 'package:flutter/material.dart';

/// Brand palette. Warm Moroccan craft: burnt orange + saffron for appetite,
/// Majorelle blue as the zellige/ornament accent, cream and sand neutrals.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFFC8553D);
  // Slightly deeper tone for primary-coloured *text* (prices, links) on cream.
  static const Color primaryInk = Color(0xFF9F3F2D);
  static const Color accent = Color(0xFFEAA94E);
  static const Color terracotta = Color(0xFFC8553D);\n  static const Color paprika = Color(0xFFE1B339);\n  static const Color mintGreen = Color(0xFF6DAD7A);
  static const Color success = Color(0xFF6DAD7A);

  // Moroccan blue, used for ornament, tiles and the seasonal banner.
  static const Color majorelle = Color(0xFFE1B339);
  static const Color majorelleDeep = Color(0xFF9A7620);
  static const Color majorelleSoft = Color(0xFFFFF1CF);

  // Light neutrals
  static const Color cream = Color(0xFFFFF8EF);
  static const Color orangeTint = Color(0xFFFFEAD6);
  static const Color sand = Color(0xFFF1E8D8);
  static const Color sandDeep = Color(0xFFE5D8C2);
  static const Color charcoal = Color(0xFF2A2420);
  static const Color muted = Color(0xFF6B6259);
  static const Color lightCard = Color(0xFFFFFCF6);
  static const Color lightBorder = Color(0xFFECE3D5);
  static const Color lightOutline = Color(0xFFD9CEBC);

  // Dark neutrals
  static const Color darkBackground = Color(0xFF14161F);
  static const Color darkSurface = Color(0xFF1D202B);
  static const Color darkSurfaceElevated = Color(0xFF262A37);
  static const Color darkText = Color(0xFFF5EEE2);
  static const Color darkMuted = Color(0xFFB8AE9F);
  static const Color darkOutline = Color(0xFF454858);
  static const Color darkBorder = Color(0xFF343746);

  // Dark accents (slightly desaturated)
  static const Color darkPrimary = Color(0xFFEAA94E);
  static const Color darkAccent = Color(0xFFE1B339);
  static const Color darkTerracotta = Color(0xFFE58A75);
  static const Color darkSuccess = Color(0xFF8CCB96);
  static const Color darkMajorelle = Color(0xFFF0CA72);

  // Convenience alias kept for older code.
  static const Color lightPrimary = primary;
}
