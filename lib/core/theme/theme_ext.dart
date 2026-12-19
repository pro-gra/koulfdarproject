import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Shortcuts so widgets never hard-code light/dark colours.
extension ThemeContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get scheme => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);

  /// Surface for cards, sheets and floating bars.
  Color get cardColor => isDark ? AppColors.darkSurface : AppColors.lightCard;

  /// Page background.
  Color get pageColor => isDark ? AppColors.darkBackground : AppColors.cream;

  /// Hairline border colour.
  Color get borderColor => scheme.outlineVariant;

  /// Secondary text colour.
  Color get mutedColor => scheme.onSurfaceVariant;

  /// Primary used for text-sized elements (prices, links).
  Color get inkPrimary => isDark ? AppColors.darkPrimary : AppColors.primaryInk;

  /// Saffron ornament accent. Kept under the legacy getter name for compatibility.
  Color get tileBlue => isDark ? AppColors.darkMajorelle : AppColors.majorelle;

  /// Saffron accent.
  Color get saffron => isDark ? AppColors.darkAccent : AppColors.accent;

  /// Soft fill used behind icons and pills.
  Color get softFill =>
      isDark ? AppColors.darkSurfaceElevated : AppColors.sand;

  /// Soft orange tint.
  Color get orangeTint =>
      isDark ? const Color(0xFF3A2A22) : AppColors.orangeTint;

  /// Soft saffron tint, used for category tiles and accepted-order states.
  Color get blueTint =>
      isDark ? const Color(0xFF59402A) : AppColors.majorelleSoft;

  /// Soft green tint.
  Color get greenTint =>
      isDark ? const Color(0xFF1B3A30) : const Color(0xFFDDF2E9);

  Color get successColor => isDark ? AppColors.darkSuccess : AppColors.success;

  /// Returns [Duration.zero] when the user asked for reduced motion.
  Duration motion(Duration d) => reduceMotion ? Duration.zero : d;
}
