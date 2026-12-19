import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/localization/l10n_ext.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_ext.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/inputs.dart';
import '../../core/widgets/overlays.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/shapes/arch.dart';
import '../../core/widgets/shapes/zellige.dart';
import '../../core/widgets/skeletons.dart';
import '../../core/widgets/states.dart';
import '../../data/mock/mock_images.dart';
import '../../data/models/cook.dart';
import '../../data/models/dish.dart';
import '../../data/providers/catalog_providers.dart';
import '../../data/providers/favorites_providers.dart';
import '../../data/providers/search_providers.dart';
import '../../data/providers/session_providers.dart';
import '../../data/repositories/catalog_repository.dart';

/// Buyer home: greeting, search, categories, seasonal banner and carousels.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Catalog> catalog = ref.watch(catalogProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(catalogProvider);
            await ref.read(catalogProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            children: <Widget>[
              const _Header(),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutter,
                ),
                child: SearchField(
                  readOnly: true,
                  hint: context.l10n.homeSearchHint,
                  onTap: () => context.go('/b/search'),
                ),
              ),
              const SizedBox(height: 20),
              const _Categories(),
              if (AppConfig.seasonalBannerEnabled) ...<Widget>[
                const SizedBox(height: 20),
                const _SeasonalBanner(),
              ],
              const SizedBox(height: 24),
              ...catalog.when(
                data: (Catalog c) => _content(context, ref, c),
                loading: () => _skeleton(context),
                error: (Object e, StackTrace s) => <Widget>[
                  ErrorState(
                    onRetry: () => ref.invalidate(catalogProvider),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, WidgetRef ref, Catalog c) {
    final Set<String> favorites = ref.watch(favoriteDishesProvider);

    final List<Dish> near = c.dishes
        .where((Dish d) => d.isActive && d.availableToday && !d.soldOut)
        .toList()
      ..sort((Dish a, Dish b) {
        final double da = c.cook(a.cookId)?.distanceKm ?? 99;
        final double db = c.cook(b.cookId)?.distanceKm ?? 99;
        return da.compareTo(db);
      });

    final List<Cook> top = <Cook>[...c.cooks]
      ..sort((Cook a, Cook b) => b.ratingAvg.compareTo(a.ratingAvg));

    final List<Dish> fresh = c.dishes.where((Dish d) => d.isNew).toList()
      ..sort((Dish a, Dish b) => b.ratingAvg.compareTo(a.ratingAvg));
    final List<Dish> fresher = fresh.length.isOdd && fresh.length > 1
        ? fresh.sublist(0, fresh.length - 1)
        : fresh;

    Widget dishCard(Dish d, String prefix, {double? width}) {
      final String tag = '$prefix-${d.id}';
      return DishCard(
        dish: d,
        cook: c.cook(d.cookId),
        width: width,
        heroTag: tag,
        isFavorite: favorites.contains(d.id),
        onFavorite: () =>
            ref.read(favoriteDishesProvider.notifier).toggle(d.id),
        onTap: () => context.push('/dish/${d.id}', extra: tag),
      );
    }

    return <Widget>[
      Appear(
        index: 1,
        child: SectionHeader(
          title: context.l10n.homeNearTitle,
          actionLabel: context.l10n.seeAll,
          onAction: () => context.go('/b/search'),
        ),
      ),
      const SizedBox(height: 12),
      if (near.isEmpty)
        EmptyState(
          title: context.l10n.emptyTitle,
          message: context.l10n.homeEmptyBody,
        )
      else
        Appear(
          index: 2,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final Dish d in near.take(8))
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 14),
                    child: dishCard(d, 'home-near', width: 200),
                  ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 28),
      SectionHeader(title: context.l10n.homeTopCooks, ornament: true),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final Cook cook in top.take(8))
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: CookCard(
                  cook: cook,
                  onTap: () => context.push('/cook/${cook.id}'),
                ),
              ),
          ],
        ),
      ),
      if (fresher.isNotEmpty) ...<Widget>[
        const SizedBox(height: 28),
        SectionHeader(title: context.l10n.homeNewTitle),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < fresher.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: dishCard(fresher[i], 'home-new')),
                      const SizedBox(width: 14),
                      Expanded(
                        child: i + 1 < fresher.length
                            ? dishCard(fresher[i + 1], 'home-new')
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _skeleton(BuildContext context) {
    return <Widget>[
      const SectionHeader(title: ' '),
      const SizedBox(height: 12),
      const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DishCardSkeleton(width: 200),
            SizedBox(width: 14),
            DishCardSkeleton(width: 200),
            SizedBox(width: 14),
            DishCardSkeleton(width: 200),
          ],
        ),
      ),
      const SizedBox(height: 28),
      const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CookCardSkeleton(),
            SizedBox(width: 12),
            CookCardSkeleton(),
            SizedBox(width: 12),
            CookCardSkeleton(),
          ],
        ),
      ),
    ];
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final String greeting = session.signedIn
        ? context.l10n.homeGreeting(session.name)
        : context.l10n.homeGreetingGuest;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.gutter,
        12,
        8,
        0,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.headlineMedium,
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: context.scheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${context.l10n.homeCooksNear} ${AppConfig.city}',
                      style: context.text.labelMedium?.copyWith(
                        color: context.mutedColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppIconButton(
            icon: Icons.notifications_none_rounded,
            semanticLabel: context.l10n.semNotifications,
            onPressed: () => showAppSnack(
              context,
              context.l10n.homeNoNotifications,
              icon: Icons.notifications_none_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _Categories extends ConsumerWidget {
  const _Categories();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final List<(Color, Color)> palette = <(Color, Color)>[
      (context.orangeTint, context.inkPrimary),
      (context.blueTint, context.tileBlue),
      (context.greenTint, context.successColor),
      (
        AppColors.accent.withValues(alpha: context.isDark ? 0.2 : 0.26),
        context.isDark ? AppColors.darkAccent : const Color(0xFF855400),
      ),
    ];

    void open(DishCategory? category) {
      ref.read(searchFiltersProvider.notifier).setCategory(category);
      context.go('/b/search');
    }

    final List<DishCategory> all = DishCategory.values;
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        itemCount: all.length + 1,
        separatorBuilder: (BuildContext c, int i) => const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int i) {
          final (Color tint, Color ink) = palette[i % palette.length];
          if (i == 0) {
            return CategoryTile(
              icon: Icons.apps_rounded,
              label: l10n.catAll,
              selected: true,
              tint: tint,
              ink: ink,
              onTap: () => open(null),
            );
          }
          final DishCategory category = all[i - 1];
          return CategoryTile(
            icon: category.icon,
            label: category.label(l10n),
            selected: false,
            tint: tint,
            ink: ink,
            onTap: () => open(category),
          );
        },
      ),
    );
  }
}

class _SeasonalBanner extends ConsumerWidget {
  const _SeasonalBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: PressScaleBanner(
        onTap: () {
          ref
              .read(searchFiltersProvider.notifier)
              .setCategory(DishCategory.sweets);
          context.go('/b/search');
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[AppColors.majorelle, AppColors.majorelleDeep],
            ),
            borderRadius: BorderRadius.circular(AppRadii.hero),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.hero),
            child: ZelligeBackground(
              color: Colors.white.withValues(alpha: 0.09),
              cell: 44,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 16, 20),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.homeBannerTitle,
                            style: context.text.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.homeBannerBody,
                            style: context.text.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.86),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              l10n.homeBannerCta,
                              style: context.text.labelMedium?.copyWith(
                                color: AppColors.charcoal,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 92,
                      height: 116,
                      child: ArchFrame(
                        ringWidth: 2.5,
                        ringColor: AppColors.accent,
                        child: AppImage(url: MockImages.dessert),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tap target with the shared press-scale feedback, used for the banner.
class PressScaleBanner extends StatelessWidget {
  const PressScaleBanner({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}
