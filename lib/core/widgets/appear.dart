import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_motion.dart';
import '../theme/theme_ext.dart';

/// Staggered entrance: fade + small upward slide. [index] sets the stagger
/// position (capped), so lists feel like they pour in.
class Appear extends StatelessWidget {
  const Appear({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 0.06,
    this.stepMs = 55,
  });

  final Widget child;
  final int index;
  final double offset;
  final int stepMs;

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) {
      return child;
    }
    final int slot = index.clamp(0, 8).toInt();
    return child
        .animate(delay: Duration(milliseconds: slot * stepMs))
        .fadeIn(duration: AppMotion.page, curve: AppMotion.enter)
        .slideY(
          begin: offset,
          end: 0,
          duration: AppMotion.page,
          curve: AppMotion.enter,
        );
  }
}
