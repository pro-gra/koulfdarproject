import 'package:flutter/material.dart';

import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/theme_ext.dart';
import 'press_scale.dart';

/// Two or three option segmented control with a sliding selection pill.
/// Each segment has a 48dp hit area.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.icons,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final List<IconData>? icons;

  @override
  Widget build(BuildContext context) {
    final int n = labels.length;
    final double x = n <= 1 ? 0 : -1 + 2 * index / (n - 1);

    return Container(
      height: 56,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.softFill,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Stack(
        children: <Widget>[
          AnimatedAlign(
            duration: context.motion(const Duration(milliseconds: 250)),
            curve: Curves.easeOutCubic,
            alignment: AlignmentDirectional(x, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / n,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  boxShadow: AppShadows.soft,
                ),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              for (int i = 0; i < n; i++)
                Expanded(
                  child: PressScale(
                    onTap: () => onChanged(i),
                    scale: 0.97,
                    child: Semantics(
                      selected: i == index,
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (icons != null) ...<Widget>[
                              Icon(
                                icons![i],
                                size: 18,
                                color: i == index
                                    ? context.inkPrimary
                                    : context.mutedColor,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(
                                labels[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.labelLarge?.copyWith(
                                  color: i == index
                                      ? context.inkPrimary
                                      : context.mutedColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
