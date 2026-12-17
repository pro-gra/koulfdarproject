import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
    Locale('en'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? value =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(value != null, 'AppLocalizations is not available in this context.');
    return value!;
  }

  String get appTagline => _value(
        ar: 'أكل الدار، قريب ليك',
        fr: 'Le goût du fait maison, près de chez vous',
        en: 'Homemade goodness, right around the corner',
      );

  String get locationLabel => _value(
        ar: 'الدار البيضاء، المغرب',
        fr: 'Casablanca, Maroc',
        en: 'Casablanca, Morocco',
      );

  String get searchHint => _value(
        ar: 'قلب على طبق ولا طباخة...',
        fr: 'Chercher un plat ou une cuisinière...',
        en: 'Search dishes or home cooks...',
      );

  String get todaySelection => _value(
        ar: 'متوفر اليوم',
        fr: 'Disponible aujourd’hui',
        en: 'Available today',
      );

  String get categories => _value(ar: 'التصنيفات', fr: 'Catégories', en: 'Categories');
  String get nearYou => _value(ar: 'قريب ليك', fr: 'Près de chez vous', en: 'Near you');
  String get seeAll => _value(ar: 'شوف الكل', fr: 'Tout voir', en: 'See all');
  String get home => _value(ar: 'الرئيسية', fr: 'Accueil', en: 'Home');
  String get favorites => _value(ar: 'المفضلة', fr: 'Favoris', en: 'Favorites');
  String get orders => _value(ar: 'الطلبات', fr: 'Commandes', en: 'Orders');
  String get profile => _value(ar: 'حسابي', fr: 'Profil', en: 'Profile');
  String get welcomeTitle => _value(
        ar: 'الذوق ديال الدار،\nفي حومتك.',
        fr: 'Le goût de la maison,\njuste dans votre quartier.',
        en: 'A taste of home,\nright in your neighborhood.',
      );
  String get welcomeBody => _value(
        ar: 'اكتشف الماكلة البلدية لي كيوجدوها الطباخات القريبين ليك.',
        fr: 'Découvrez les bons petits plats préparés par les cuisinières de votre quartier.',
        en: 'Discover comforting homemade dishes prepared by cooks in your neighborhood.',
      );
  String get exploreDishes => _value(ar: 'اكتشف الأطباق', fr: 'Découvrir les plats', en: 'Explore dishes');
  String get emptyNearby => _value(
        ar: 'ما كايناش أطباق قريبة دابا. رجع من بعد!',
        fr: 'Aucun plat à proximité pour le moment. Revenez bientôt !',
        en: 'No nearby dishes just yet. Check back soon!',
      );
  String get demoSectionTitle => _value(ar: 'أطباق من حومتك', fr: 'Les bons plats du quartier', en: 'Good food from your neighborhood');
  String get demoSectionBody => _value(
        ar: 'قريباً غادي تلقى هنا أطباق حقيقية من طباخات موثوقات.',
        fr: 'Bientôt, vous trouverez ici de vrais plats de cuisinières vérifiées.',
        en: 'Real dishes from trusted home cooks will appear here soon.',
      );

  String _value({required String ar, required String fr, required String en}) {
    switch (locale.languageCode) {
      case 'ar':
        return ar;
      case 'en':
        return en;
      default:
        return fr;
    }
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any(
        (Locale supported) => supported.languageCode == locale.languageCode,
      );

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}