import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/theme_ext.dart';
import 'shapes/zellige.dart';

/// Designed fallback shown while an image loads or when it fails: a warm
/// tile with a faint zellige pattern and a food icon.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, this.icon = Icons.restaurant_rounded});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.softFill,
      child: ZelligeBackground(
        color: context.borderColor.withValues(alpha: 0.9),
        cell: 40,
        child: Center(
          child: Icon(
            icon,
            size: 28,
            color: context.mutedColor.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}

/// Network image with cache, fade-in and a designed fallback.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.semanticLabel,
    this.icon = Icons.restaurant_rounded,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? semanticLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    Widget image = url.isEmpty
        ? ImagePlaceholder(icon: icon)
        : CachedNetworkImage(
            imageUrl: url,
            width: width,
            height: height,
            fit: fit,
            fadeInDuration: context.motion(const Duration(milliseconds: 250)),
            fadeOutDuration: Duration.zero,
            placeholder: (BuildContext c, String u) =>
                ImagePlaceholder(icon: icon),
            errorWidget: (BuildContext c, String u, Object e) =>
                ImagePlaceholder(icon: icon),
          );

    if (width != null || height != null) {
      image = SizedBox(width: width, height: height, child: image);
    }
    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }

    if (semanticLabel == null) {
      return ExcludeSemantics(child: image);
    }
    return Semantics(image: true, label: semanticLabel, child: image);
  }
}
