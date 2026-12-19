import 'package:flutter/material.dart';

/// Koulfdar's Moroccan Earth & Saffron palette.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFFC8553D);
  static const Color primaryInk = Color(0xFF9F3F2D);
  static const Color accent = Color(0xFFEAA94E);
  static const Color terracotta = Color(0xFFC8553D);
  static const Color paprika = Color(0xFFE1B339);
  static const Color mintGreen = Color(0xFF6DAD7A);
  static const Color success = Color(0xFF6DAD7A);

  // Saffron is the secondary accent; legacy names remain for compatibility.
  static const Color majorelle = Color(0xFFE1B339);
  static const Color majorelleDeep = Color(0xFF9A7620);
  static const Color majorelleSoft = Color(0xFFFFF1CF);

  // Light surfaces: warm cream, clean white cards, and sand borders.
  static const Color cream = Color(0xFFFFF8EF);
  static const Color orangeTint = Color(0xFFFBE8E1);
  static const Color sand = Color(0xFFEDE4D8);
  static const Color sandDeep = Color(0xFFE2D5C6);
  static const Color charcoal = Color(0xFF282522);
  static const Color muted = Color(0xFF81766B);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFEDE4D8);
  static const Color lightOutline = Color(0xFFD8CBBE);

  // Warm dark mode, avoiding the cold navy cast of generic app themes.
  static const Color darkBackground = Color(0xFF191512);
  static const Color darkSurface = Color(0xFF241D19);
  static const Color darkSurfaceElevated = Color(0xFF302620);
  static const Color darkText = Color(0xFFFFF5EA);
  static const Color darkMuted = Color(0xFFC2B3A4);
  static const Color darkOutline = Color(0xFF665449);
  static const Color darkBorder = Color(0xFF44362E);

  // Accents tuned for contrast on warm dark surfaces.
  static const Color darkPrimary = Color(0xFFE58A75);
  static const Color darkAccent = Color(0xFFF0BB70);
  static const Color darkTerracotta = Color(0xFFE58A75);
  static const Color darkSuccess = Color(0xFF8CCB96);
  static const Color darkMajorelle = Color(0xFFF0CA72);

  // Convenience alias kept for older code.
  static const Color lightPrimary = primary;
}
