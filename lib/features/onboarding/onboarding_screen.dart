import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n_ext.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_ext.dart';
import '../../core/theme/locale_provider.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/shapes/arch.dart';
import '../../core/widgets/shapes/zellige.dart';
import '../../data/providers/session_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _pages = 3;
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingSeenProvider.notifier).set(true);
    if (mounted) context.go('/b/home');
  }

  Future<void> _createAccount() async {
    await ref.read(onboardingSeenProvider.notifier).set(true);
    if (mounted) context.go('/login');
  }

  Future<void> _applyAsCook() async {
    await ref.read(onboardingSeenProvider.notifier).set(true);
    if (!mounted) return;
    if (FirebaseAuth.instance.currentUser == null) {
      context.go('/login?next=/cook/apply');
    } else {
      context.go('/cook/apply');
    }
  }

  void _next() {
    if (_index >= _pages - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: context.motion(const Duration(milliseconds: 320)),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final List<(String, String)> copy = <(String, String)>[
      (l10n.onbTitle1, l10n.onbBody1),
      (l10n.onbTitle2, l10n.onbBody2),
      (l10n.onbTitle3, l10n.onbBody3),
    ];
    final bool last = _index == _pages - 1;
    final language = Localizations.localeOf(context).languageCode;
    final guestLabel = language == 'ar' ? 'تصفح كضيف' : language == 'fr' ? 'Explorer en invité' : 'Explore as guest';
    final accountLabel = language == 'ar' ? 'دخول أو إنشاء حساب' : language == 'fr' ? 'Se connecter ou créer un compte' : 'Sign in or create an account';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 0),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: <Widget>[
                    const Spacer(),
                    if (!last)
                      TextButton(
                        onPressed: _finish,
                        child: Text(l10n.skip),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages,
                onPageChanged: (int i) => setState(() => _index = i),
                itemBuilder: (BuildContext context, int i) => _Slide(
                  index: i,
                  title: copy[i].$1,
                  body: copy[i].$2,
                  showLanguages: i == 0,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                8,
                AppSpacing.gutter,
                20,
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      for (int i = 0; i < _pages; i++)
                        AnimatedContainer(
                          duration:
                              context.motion(const Duration(milliseconds: 220)),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _index ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? context.scheme.primary
                                : context.borderColor,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: last ? guestLabel : l10n.next,
                    onPressed: _next,
                    icon: last ? Icons.explore_rounded : Icons.arrow_forward_rounded,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _createAccount,
                    child: Text(accountLabel),
                  ),
                  if (last)
                    TextButton.icon(
                      onPressed: _applyAsCook,
                      icon: const Icon(Icons.soup_kitchen_outlined),
                      label: Text(language == 'ar'
                          ? 'بغيت نولي طباخ'
                          : language == 'fr'
                              ? 'Je veux devenir cuisinier'
                              : 'I want to become a cook'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide extends ConsumerWidget {
  const _Slide({
    required this.index,
    required this.title,
    required this.body,
    required this.showLanguages,
  });

  final int index;
  final String title;
  final String body;
  final bool showLanguages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _SlideArt(index: index),
                const SizedBox(height: 32),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.text.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.mutedColor,
                  ),
                ),
                if (showLanguages) ...<Widget>[
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.onbChooseLanguage,
                    style: context.text.labelMedium?.copyWith(
                      color: context.mutedColor,
                    ),
                  ),
                  const _LanguageChips(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageChips extends ConsumerWidget {
  const _LanguageChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? current = ref.watch(localeProvider)?.languageCode;
    const List<(String, String)> languages = <(String, String)>[
      ('ar', 'العربية'),
      ('en', 'English'),
      ('fr', 'Français'),
    ];
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: <Widget>[
        for (final (String code, String name) in languages)
          AppChip(
            label: name,
            selected: current == code,
            onTap: () =>
                ref.read(localeProvider.notifier).setLocale(Locale(code)),
          ),
      ],
    );
  }
}

class _SlideArt extends StatelessWidget {
  const _SlideArt({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final List<IconData> icons = <IconData>[
      Icons.soup_kitchen_rounded,
      Icons.touch_app_rounded,
      Icons.storefront_rounded,
    ];
    final List<Color> tints = <Color>[
      context.orangeTint,
      context.blueTint,
      context.greenTint,
    ];
    final List<Color> inks = <Color>[
      context.scheme.primary,
      context.tileBlue,
      context.successColor,
    ];
    final Color ink = inks[index];

    return Appear(
      key: ValueKey<int>(index),
      child: SizedBox(
        width: 220,
        height: 250,
        child: ArchFrame(
          ringWidth: 3,
          ringColor: context.saffron,
          child: ColoredBox(
            color: tints[index],
            child: ZelligeBackground(
              color: ink.withValues(alpha: 0.16),
              cell: 38,
              child: Center(
                child: Icon(icons[index], size: 92, color: ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
