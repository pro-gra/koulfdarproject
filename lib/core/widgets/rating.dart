import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../localization/l10n_ext.dart';
import '../theme/theme_ext.dart';
import '../utils/format.dart';
import 'press_scale.dart';

/// Star + average (+ optional count).
class RatingBadge extends StatelessWidget {
  const RatingBadge({
    super.key,
    required this.rating,
    this.count,
    this.size = 14,
  });

  final double rating;
  final int? count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final TextStyle? base = context.text.labelMedium?.copyWith(
      fontSize: size,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    return Semantics(
      label: context.l10n.semRating(formatRating(rating)),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.star_rounded, size: size + 4, color: context.saffron),
          const SizedBox(width: 2),
          Text(
            formatRating(rating),
            style: base?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (count != null) ...<Widget>[
            const SizedBox(width: 3),
            Text(
              context.l10n.ratingCount(count.toString()),
              style: base?.copyWith(color: context.mutedColor),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tappable 1-5 star selector.
class RatingInput extends StatelessWidget {
  const RatingInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 40,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 1; i <= 5; i++)
          PressScale(
            onTap: () => onChanged(i),
            scale: 0.85,
            semanticLabel: context.l10n.semRating(i.toString()),
            child: SizedBox(
              width: size + 8,
              height: 48,
              child: AnimatedSwitcher(
                duration: context.motion(const Duration(milliseconds: 180)),
                transitionBuilder: (Widget child, Animation<double> anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  i <= value ? Icons.star_rounded : Icons.star_border_rounded,
                  key: ValueKey<bool>(i <= value),
                  size: size,
                  color: i <= value ? context.saffron : context.mutedColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
