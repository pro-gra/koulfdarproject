import 'package:flutter/material.dart';

import '../../localization/l10n_ext.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../theme/theme_ext.dart';
import '../shapes/arch.dart';
import '../shapes/zellige.dart';

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter({required this.fill, required this.star});

  final Color fill;
  final Color star;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(archPath(size), Paint()..color = fill);
    canvas.save();
    canvas.translate(size.width / 2, size.height * 0.62);
    canvas.drawPath(khatamPath(size.width * 0.27), Paint()..color = star);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter old) =>
      old.fill != fill || old.star != star;
}

/// Arch + 8-point star mark.
class KoulfdarMark extends StatelessWidget {
  const KoulfdarMark({super.key, this.size = 40, this.color, this.starColor});

  final double size;
  final Color? color;
  final Color? starColor;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 0.82,
        height: size,
        child: CustomPaint(
          painter: _LogoMarkPainter(
            fill: color ?? context.scheme.primary,
            star: starColor ?? AppColors.accent,
          ),
        ),
      ),
    );
  }
}

/// Mark + wordmark, localized (Latin display face / Arabic script).
class KoulfdarWordmark extends StatelessWidget {
  const KoulfdarWordmark({
    super.key,
    this.fontSize = 28,
    this.color,
    this.showMark = true,
  });

  final double fontSize;
  final Color? color;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    final Color ink = color ?? context.scheme.onSurface;
    return Semantics(
      header: true,
      label: context.l10n.appName,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showMark) ...<Widget>[
              KoulfdarMark(size: fontSize * 1.25),
              SizedBox(width: fontSize * 0.32),
            ],
            Text(
              context.l10n.appName,
              style: AppTypography.wordmark(
                arabic: context.isArabic,
                size: fontSize,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
