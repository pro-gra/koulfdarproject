import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Type scale. Latin headings use Fraunces; Arabic uses IBM Plex Sans Arabic
/// (Fraunces has no Arabic glyphs, so we switch families by script).
abstract final class AppTypography {
  static TextTheme textTheme(Color textColor, {bool arabic = false}) {
    final TextTheme base = GoogleFonts.ibmPlexSansArabicTextTheme();

    TextStyle display(double size, double height) {
      if (arabic) {
        return GoogleFonts.ibmPlexSansArabic(
          fontSize: size,
          height: height + 0.12,
          fontWeight: FontWeight.w700,
          color: textColor,
        );
      }
      return GoogleFonts.fraunces(
        fontSize: size,
        height: height,
        fontWeight: FontWeight.w600,
        color: textColor,
      );
    }

    TextStyle ui(
      double size,
      double height, {
      FontWeight weight = FontWeight.w400,
    }) {
      return GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        height: height,
        fontWeight: weight,
        color: textColor,
      );
    }

    return base.copyWith(
      displayLarge: display(48, 1.12),
      displayMedium: display(40, 1.15),
      displaySmall: display(34, 1.2),
      headlineLarge: display(30, 1.2),
      headlineMedium: display(26, 1.25),
      headlineSmall: display(22, 1.3),
      titleLarge: ui(20, 1.45, weight: FontWeight.w600),
      titleMedium: ui(16, 1.5, weight: FontWeight.w600),
      titleSmall: ui(14, 1.5, weight: FontWeight.w600),
      bodyLarge: ui(16, 1.65),
      bodyMedium: ui(14, 1.6),
      bodySmall: ui(12, 1.55),
      labelLarge: ui(14, 1.4, weight: FontWeight.w600),
      labelMedium: ui(12, 1.4, weight: FontWeight.w500),
      labelSmall: ui(11, 1.4, weight: FontWeight.w500),
    );
  }

  /// Display style for the wordmark and big numbers.
  static TextStyle wordmark({
    required bool arabic,
    required double size,
    required Color color,
  }) {
    if (arabic) {
      return GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        height: 1.1,
        fontWeight: FontWeight.w700,
        color: color,
      );
    }
    return GoogleFonts.fraunces(
      fontSize: size,
      height: 1.05,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: color,
    );
  }
}
