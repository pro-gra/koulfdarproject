import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_radii.dart';
import '../theme/theme_ext.dart';

/// Shimmering placeholder block. Falls back to a still block when the user
/// asked for reduced motion.
class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 10,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final BoxDecoration shape = BoxDecoration(
      color: Colors.white,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(radius),
    );
    final Widget block = Container(
      width: circle ? height : width,
      height: height,
      decoration: shape,
    );

    if (context.reduceMotion) {
      return Container(
        width: circle ? height : width,
        height: height,
        decoration: shape.copyWith(color: context.softFill),
      );
    }
    return ExcludeSemantics(
      child: Shimmer.fromColors(
        baseColor: context.softFill,
        highlightColor:
            context.isDark ? const Color(0xFF353947) : const Color(0xFFFAF4E9),
        child: block,
      ),
    );
  }
}

class DishCardSkeleton extends StatelessWidget {
  const DishCardSkeleton({super.key, this.width});

  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadii.card),
              ),
              child: const Skeleton(height: 400, radius: 0),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 12, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Skeleton(height: 14, width: 130),
                SizedBox(height: 8),
                Skeleton(height: 11, width: 80),
                SizedBox(height: 12),
                Skeleton(height: 14, width: 64),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DishRowSkeleton extends StatelessWidget {
  const DishRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: context.borderColor),
      ),
      child: const Row(
        children: <Widget>[
          Skeleton(width: 88, height: 88, radius: 16),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Skeleton(height: 14, width: 150),
                SizedBox(height: 8),
                Skeleton(height: 11, width: 90),
                SizedBox(height: 18),
                Skeleton(height: 14, width: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CookCardSkeleton extends StatelessWidget {
  const CookCardSkeleton({super.key, this.width = 156});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: context.borderColor),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Skeleton(width: 76, height: 88, radius: 36),
          SizedBox(height: 12),
          Skeleton(height: 14, width: 90),
          SizedBox(height: 8),
          Skeleton(height: 11, width: 60),
        ],
      ),
    );
  }
}
