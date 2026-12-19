import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/localization/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/locale_provider.dart';
import '../core/theme/theme_provider.dart';
import '../features/home/home_screen.dart';
final GoRouter _router=GoRouter(routes:<RouteBase>[GoRoute(path:'/',builder:(context,state)=>const HomeScreen())]);
class KoulfdarApp extends ConsumerWidget{
 const KoulfdarApp({super.key});
 @override Widget build(BuildContext context,WidgetRef ref){
  final ThemeMode mode=ref.watch(themeModeProvider);final Locale? locale=ref.watch(localeProvider);
  return MaterialApp.router(title:'Koulfdar',debugShowCheckedModeBanner:false,theme:AppTheme.light(locale),darkTheme:AppTheme.dark(locale),themeMode:mode,locale:locale,supportedLocales:AppLocalizations.supportedLocales,localizationsDelegates:AppLocalizations.localizationsDelegates,routerConfig:_router);
 }
}