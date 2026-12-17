import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/config/app_config.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/app_spacing.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final Locale? selectedLocale = ref.watch(localeProvider);
    final String languageCode =
        (selectedLocale ?? Localizations.localeOf(context)).languageCode;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        children: <Widget>[
          CircleAvatar(
            radius: 38,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Icon(Icons.person_rounded,
                size: 38, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 14),
          Text('Welcome to ${AppConfig.appName}',
              textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text('Browse freely. Sign in when you are ready to order.',
              textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 28),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('Language'),
                  subtitle: Text(languageCode.toUpperCase()),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showLanguagePicker(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restaurant_rounded),
                  title: const Text('Become a cook'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showComingSoon(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: const Text('Privacy and terms'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showComingSoon(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              title: const Text('العربية'),
              onTap: () {
                ref.read(localeProvider.notifier).state = const Locale('ar');
                Navigator.of(sheetContext).pop();
              },
            ),
            ListTile(
              title: const Text('Français'),
              onTap: () {
                ref.read(localeProvider.notifier).state = const Locale('fr');
                Navigator.of(sheetContext).pop();
              },
            ),
            ListTile(
              title: const Text('English'),
              onTap: () {
                ref.read(localeProvider.notifier).state = const Locale('en');
                Navigator.of(sheetContext).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This feature is implemented in a later build step.')),
    );
  }
}