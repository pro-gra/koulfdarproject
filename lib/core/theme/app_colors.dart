import 'package:flutter/material.dart';

/// Koulfdar brand: confident Moroccan orange first, olive-oil green second.
abstract final class AppColors {
  // Primary brand orange: logo, primary actions, selected navigation.
  static const Color primary = Color(0xFFE76532);
  static const Color primaryInk = Color(0xFFB94720);
  static const Color terracotta = Color(0xFFE76532);
  static const Color darkPrimary = Color(0xFFFF8758);
  static const Color darkTerracotta = Color(0xFFFF9878);

  // Secondary olive-oil green: supporting labels, subtle accents and craft details.
  static const Color accent = Color(0xFF747A3D);
  static const Color olive = Color(0xFF747A3D);
  static const Color oliveDeep = Color(0xFF535A2B);
  static const Color oliveSoft = Color(0xFFE9EBD9);
  static const Color majorelle = olive;
  static const Color majorelleDeep = oliveDeep;
  static const Color majorelleSoft = oliveSoft;
  static const Color darkAccent = Color(0xFFB6BD78);
  static const Color darkMajorelle = Color(0xFFB6BD78);

  // Supporting food and status tones.
  static const Color paprika = Color(0xFFF2B36D);
  static const Color mintGreen = Color(0xFF4E8B70);
  static const Color success = Color(0xFF4E8B70);
  static const Color darkSuccess = Color(0xFF8BC5A4);

  // Light neutrals.
  static const Color cream = Color(0xFFFFF8F1);
  static const Color orangeTint = Color(0xFFFCE7DA);
  static const Color sand = Color(0xFFF2E6DA);
  static const Color sandDeep = Color(0xFFE5D3C2);
  static const Color charcoal = Color(0xFF2B211C);
  static const Color muted = Color(0xFF76675F);
  static const Color lightCard = Color(0xFFFFFCF8);
  static const Color lightBorder = Color(0xFFECE0D5);
  static const Color lightOutline = Color(0xFFD8C8BA);

  // Dark neutrals.
  static const Color darkBackground = Color(0xFF191613);
  static const Color darkSurface = Color(0xFF24201C);
  static const Color darkSurfaceElevated = Color(0xFF302923);
  static const Color darkText = Color(0xFFFFF3E9);
  static const Color darkMuted = Color(0xFFC2B2A5);
  static const Color darkOutline = Color(0xFF625247);
  static const Color darkBorder = Color(0xFF40372F);

  static const Color lightPrimary = primary;
}