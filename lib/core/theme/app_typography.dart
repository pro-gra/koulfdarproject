import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTypography {
  static TextTheme textTheme(Color textColor) {
    final TextTheme base = GoogleFonts.ibmPlexSansArabicTextTheme();

    return base.copyWith(
      displayLarge: GoogleFonts.fraunces(
        fontSize: 48,
        height: 1.12,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      displayMedium: GoogleFonts.fraunces(
        fontSize: 40,
        height: 1.15,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      displaySmall: GoogleFonts.fraunces(
        fontSize: 34,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      headlineLarge: GoogleFonts.fraunces(
        fontSize: 30,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 26,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      headlineSmall: GoogleFonts.fraunces(
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleLarge: GoogleFonts.ibmPlexSansArabic(
        fontSize: 20,
        height: 1.45,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleMedium: GoogleFonts.ibmPlexSansArabic(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleSmall: GoogleFonts.ibmPlexSansArabic(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: GoogleFonts.ibmPlexSansArabic(
        fontSize: 16,
        height: 1.65,
        color: textColor,
      ),
      bodyMedium: GoogleFonts.ibmPlexSansArabic(
        fontSize: 14,
        height: 1.6,
        color: textColor,
      ),
      bodySmall: GoogleFonts.ibmPlexSansArabic(
        fontSize: 12,
        height: 1.55,
        color: textColor,
      ),
      labelLarge: GoogleFonts.ibmPlexSansArabic(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      labelMedium: GoogleFonts.ibmPlexSansArabic(
        fontSize: 12,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
      labelSmall: GoogleFonts.ibmPlexSansArabic(
        fontSize: 11,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
    );
  }
}
