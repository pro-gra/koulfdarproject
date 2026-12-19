import 'package:flutter/material.dart';

import '../../data/models/dish.dart';
import '../../data/models/order.dart';
import '../localization/l10n_ext.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/theme_ext.dart';
import '../utils/labels.dart';
import 'press_scale.dart';
import 'shapes/zellige.dart';

/// Filter / selection chip with a 48dp hit area.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.scheme;
    final Color fg = selected ? scheme.onPrimary : scheme.onSurface;

    return PressScale(
      onTap: onTap,
      scale: 0.95,
      child: Semantics(
        selected: selected,
        child: SizedBox(
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: context.motion(const Duration(milliseconds: 180)),
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? scheme.primary : context.cardColor,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                border: Border.all(
                  color: selected ? scheme.primary : context.borderColor,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 18, color: fg),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: context.text.labelLarge?.copyWith(color: fg),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mosaic-inspired category tile: tinted card, faint zellige, icon, label.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.tint,
    required this.ink,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color tint;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.scheme;
    return PressScale(
      onTap: onTap,
      scale: 0.95,
      child: Semantics(
        selected: selected,
        child: SizedBox(
          width: 84,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: context.motion(const Duration(milliseconds: 180)),
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                  border: Border.all(
                    color: selected ? scheme.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.card - 2),
                  child: ZelligeBackground(
                    color: ink.withValues(alpha: 0.14),
                    cell: 30,
                    child: Center(child: Icon(icon, size: 30, color: ink)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.text.labelMedium?.copyWith(
                  color: selected ? context.inkPrimary : scheme.onSurface,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small pill describing a dietary tag. Allergens are tinted warm.
class DietaryTagChip extends StatelessWidget {
  const DietaryTagChip({super.key, required this.tag});

  final DietaryTag tag;

  @override
  Widget build(BuildContext context) {
    final bool warn = tag.isAllergen;
    final Color bg = warn ? context.orangeTint : context.greenTint;
    final Color fg = warn ? context.inkPrimary : context.successColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(tag.icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            tag.label(context.l10n),
            style: context.text.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Coloured pill for an order status.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status, this.dense = false});

  final OrderStatus status;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = _colors(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 12,
        vertical: dense ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(status.icon, size: dense ? 13 : 15, color: fg),
          SizedBox(width: dense ? 4 : 6),
          Text(
            status.label(context.l10n),
            style: context.text.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: dense ? 11 : 12,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _colors(BuildContext context) {
    final bool dark = context.isDark;
    switch (status) {
      case OrderStatus.requested:
        return (
          AppColors.accent.withValues(alpha: dark ? 0.22 : 0.24),
          dark ? AppColors.darkAccent : const Color(0xFF855400),
        );
      case OrderStatus.accepted:
        return (context.blueTint, context.tileBlue);
      case OrderStatus.preparing:
        return (context.orangeTint, context.inkPrimary);
      case OrderStatus.ready:
      case OrderStatus.completed:
        return (context.greenTint, context.successColor);
      case OrderStatus.declined:
      case OrderStatus.cancelledByBuyer:
      case OrderStatus.cancelledByCook:
        return (context.scheme.errorContainer, context.scheme.onErrorContainer);
    }
  }
}
