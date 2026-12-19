import 'package:flutter/material.dart';

import '../../data/models/cook.dart';
import '../../data/models/dish.dart';
import '../localization/l10n_ext.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/theme_ext.dart';
import '../utils/format.dart';
import '../utils/localized_text.dart';
import 'app_image.dart';
import 'cook_avatar.dart';
import 'press_scale.dart';
import 'price_quantity.dart';
import 'rating.dart';

/// Heart toggle with a 48dp hit area.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.active,
    required this.onTap,
    this.onImage = true,
  });

  final bool active;
  final VoidCallback? onTap;

  /// Sits on top of a photo (white backdrop) vs. on a plain surface.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final Color idle =
        onImage ? AppColors.charcoal : context.scheme.onSurface;
    return PressScale(
      onTap: onTap,
      scale: 0.85,
      semanticLabel: active
          ? context.l10n.semUnfavorite
          : context.l10n.semFavorite,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: onImage
                  ? Colors.white.withValues(alpha: 0.92)
                  : context.cardColor,
              shape: BoxShape.circle,
              border: onImage ? null : Border.all(color: context.borderColor),
            ),
            child: AnimatedSwitcher(
              duration: context.motion(const Duration(milliseconds: 200)),
              transitionBuilder: (Widget child, Animation<double> anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                active
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey<bool>(active),
                size: 20,
                color: active ? AppColors.terracotta : idle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerBadge extends StatelessWidget {
  const _CornerBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(
          color: AppColors.charcoal,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

Widget _maybeHero(String? tag, Widget child) =>
    tag == null ? child : Hero(tag: tag, child: child);

/// Vertical dish card: photo on top, details below.
class DishCard extends StatelessWidget {
  const DishCard({
    super.key,
    required this.dish,
    required this.onTap,
    this.cook,
    this.isFavorite = false,
    this.onFavorite,
    this.width,
    this.heroTag,
  });

  final Dish dish;
  final Cook? cook;
  final bool isFavorite;
  final VoidCallback? onFavorite;
  final VoidCallback onTap;
  final double? width;

  /// Unique per screen. Pass the same tag to the detail route.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final bool unavailable = !dish.availableToday || dish.soldOut;
    final String title = context.tr(dish.title);

    return PressScale(
      onTap: onTap,
      semanticLabel: title,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: context.borderColor),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadii.card),
              ),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    _maybeHero(heroTag, AppImage(url: dish.cover)),
                    if (unavailable)
                      ColoredBox(color: Colors.black.withValues(alpha: 0.38)),
                    if (unavailable)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            dish.soldOut
                                ? context.l10n.dishSoldOut
                                : context.l10n.dishNotToday,
                            style: context.text.labelMedium?.copyWith(
                              color: AppColors.charcoal,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    if (dish.isNew)
                      PositionedDirectional(
                        top: 10,
                        start: 10,
                        child: _CornerBadge(label: context.l10n.dishNew),
                      ),
                    if (onFavorite != null)
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: FavoriteButton(
                          active: isFavorite,
                          onTap: onFavorite,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  if (cook != null) ...<Widget>[
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            context.tr(cook!.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall?.copyWith(
                              color: context.mutedColor,
                            ),
                          ),
                        ),
                        if (cook!.verified) ...<Widget>[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: context.successColor,
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      PriceTag(amount: dish.price),
                      const Spacer(),
                      RatingBadge(rating: dish.ratingAvg, size: 12),
                    ],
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

/// Horizontal dish row for lists (search results, favorites, orders).
class DishRowCard extends StatelessWidget {
  const DishRowCard({
    super.key,
    required this.dish,
    required this.onTap,
    this.cook,
    this.trailing,
    this.heroTag,
  });

  final Dish dish;
  final Cook? cook;
  final VoidCallback onTap;
  final Widget? trailing;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final String title = context.tr(dish.title);
    final bool unavailable = !dish.availableToday || dish.soldOut;

    return PressScale(
      onTap: onTap,
      semanticLabel: title,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: <Widget>[
            _maybeHero(
              heroTag,
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.md),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      AppImage(url: dish.cover),
                      if (unavailable)
                        ColoredBox(
                          color: Colors.black.withValues(alpha: 0.4),
                          child: Center(
                            child: Text(
                              dish.soldOut
                                  ? context.l10n.dishSoldOut
                                  : context.l10n.dishNotToday,
                              textAlign: TextAlign.center,
                              style: context.text.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  if (cook != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        context.tr(cook!.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.mutedColor,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      PriceTag(amount: dish.price),
                      const Spacer(),
                      RatingBadge(rating: dish.ratingAvg, size: 12),
                    ],
                  ),
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 4),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Cook tile: arch portrait, name, neighborhood, rating, distance.
class CookCard extends StatelessWidget {
  const CookCard({
    super.key,
    required this.cook,
    required this.onTap,
    this.width = 156,
  });

  final Cook cook;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      semanticLabel: context.tr(cook.name),
      child: Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: context.borderColor),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CookAvatar(url: cook.avatarUrl, size: 88, verified: cook.verified),
            const SizedBox(height: 12),
            Text(
              context.tr(cook.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.text.titleSmall,
            ),
            const SizedBox(height: 2),
            Text(
              context.tr(cook.neighborhood),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.mutedColor,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                RatingBadge(rating: cook.ratingAvg, size: 12),
                const SizedBox(width: 8),
                Text(
                  formatDistance(context, cook.distanceKm),
                  style: context.text.labelSmall?.copyWith(
                    color: context.mutedColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
