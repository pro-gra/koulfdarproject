import 'package:flutter/material.dart';

import '../../core/localization/l10n_ext.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/theme_ext.dart';
import '../../core/utils/format.dart';
import '../../data/models/review.dart';

/// One buyer review: initial avatar, name, stars, date and comment.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final String initial =
        review.author.isEmpty ? '?' : review.author.characters.first;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.orangeTint,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial.toUpperCase(),
                  style: context.text.titleSmall?.copyWith(
                    color: context.inkPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      review.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Semantics(
                      label: context.l10n.semRating(review.rating.toString()),
                      excludeSemantics: true,
                      child: Row(
                        children: <Widget>[
                          for (int i = 1; i <= 5; i++)
                            Icon(
                              i <= review.rating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 15,
                              color: context.saffron,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                formatShortDate(review.date),
                style: context.text.labelSmall?.copyWith(
                  color: context.mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(review.comment, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
