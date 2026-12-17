import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const TextTheme light = TextTheme(
    displayLarge: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -1.2, color: AppColors.text),
    headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.7, color: AppColors.text),
    headlineMedium: TextStyle(fontSize: 23, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: AppColors.text),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: AppColors.text),
    bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: AppColors.text),
    bodySmall: TextStyle(fontSize: 12, height: 1.4, color: AppColors.mutedText),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
  );

  static const TextTheme dark = TextTheme(
    displayLarge: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -1.2, color: AppColors.darkText),
    headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.7, color: AppColors.darkText),
    headlineMedium: TextStyle(fontSize: 23, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: AppColors.darkText),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.darkText),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.darkText),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: AppColors.darkText),
    bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: AppColors.darkText),
    bodySmall: TextStyle(fontSize: 12, height: 1.4, color: AppColors.darkMutedText),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
  );
}