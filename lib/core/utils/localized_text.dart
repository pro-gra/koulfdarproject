import 'package:flutter/widgets.dart';

/// A short piece of content that ships in all three app languages.
@immutable
class LocalizedText {
  const LocalizedText(this.en, this.fr, this.ar);

  /// Same text in every language (proper nouns, numbers).
  const LocalizedText.same(String value)
      : en = value,
        fr = value,
        ar = value;

  final String en;
  final String fr;
  final String ar;

  String of(Locale locale) {
    switch (locale.languageCode) {
      case 'fr':
        return fr;
      case 'ar':
        return ar;
      default:
        return en;
    }
  }
}

extension LocalizedTextContextX on BuildContext {
  /// Resolves [text] for the active locale.
  String tr(LocalizedText text) => text.of(Localizations.localeOf(this));
}
