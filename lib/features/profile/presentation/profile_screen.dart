import 'package:flutter/material.dart';

import '../../../app/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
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
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text('Browse freely. Sign in when you are ready to order.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 28),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('Language'),
                  subtitle: Text(Localizations.localeOf(context).languageCode.toUpperCase()),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showLanguagePicker(context),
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

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final LocaleOption option in LocaleOption.values)
              ListTile(
                title: Text(option.label),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Language selection: ${option.label}. Preference saving is added with settings.')),
                  );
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

enum LocaleOption {
  arabic('العربية'),
  french('Français'),
  english('English');

  const LocaleOption(this.label);
  final String label;
}