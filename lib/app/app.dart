import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/config/app_config.dart';
import '../core/localization/app_localizations.dart';
import '../core/localization/locale_provider.dart';
import '../core/theme/app_theme.dart';
import 'router/app_router.dart';

class KoulfdarApp extends ConsumerWidget {
  const KoulfdarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Locale? selectedLocale = ref.watch(localeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: AppConfig.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
      locale: selectedLocale,
      localeListResolutionCallback:
          (List<Locale>? locales, Iterable<Locale> supported) {
        if (selectedLocale != null) {
          return selectedLocale;
        }
        if (locales == null || locales.isEmpty) {
          return const Locale('fr');
        }
        for (final Locale locale in locales) {
          for (final Locale candidate in supported) {
            if (candidate.languageCode == locale.languageCode) {
              return candidate;
            }
          }
        }
        return const Locale('fr');
      },
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
