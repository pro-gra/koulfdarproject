import 'package:flutter/material.dart';

import '../localization/l10n_ext.dart';
import '../theme/app_colors.dart';
import '../theme/theme_ext.dart';
import 'app_image.dart';
import 'shapes/arch.dart';

/// Cook portrait in a horseshoe arch with a saffron-to-orange ring and an
/// optional verified badge. The arch is 0.86 as wide as it is tall.
class CookAvatar extends StatelessWidget {
  const CookAvatar({
    super.key,
    required this.url,
    this.size = 56,
    this.verified = false,
    this.ring = true,
  });

  final String url;

  /// Height of the arch.
  final double size;
  final bool verified;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final double w = size * 0.86;
    final double ringWidth = ring ? (size >= 90 ? 3.5 : 2.5) : 0;
    final double badge = (size * 0.34).clamp(18, 34).toDouble();

    return SizedBox(
      width: w + (verified ? badge * 0.25 : 0),
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          PositionedDirectional(
            start: 0,
            top: 0,
            child: ArchFrame(
              width: w,
              height: size,
              ringWidth: ringWidth,
              ringGradient: ring
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[AppColors.accent, AppColors.primary],
                    )
                  : null,
              ringColor: ring ? AppColors.accent : null,
              child: AppImage(url: url, icon: Icons.person_rounded),
            ),
          ),
          if (verified)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: VerifiedBadge(size: badge),
            ),
        ],
      ),
    );
  }
}

/// Green seal with a check mark.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.semVerified,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: context.successColor,
          shape: BoxShape.circle,
          border: Border.all(color: context.pageColor, width: 2),
        ),
        child: Icon(
          Icons.check_rounded,
          size: size * 0.66,
          color: context.isDark ? const Color(0xFF073B2A) : Colors.white,
        ),
      ),
    );
  }
}
