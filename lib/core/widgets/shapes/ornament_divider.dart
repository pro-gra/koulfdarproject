import 'package:flutter/material.dart';

import '../../theme/theme_ext.dart';
import 'zellige.dart';

class _OrnamentPainter extends CustomPainter {
  const _OrnamentPainter({required this.lineColor, required this.starColor});

  final Color lineColor;
  final Color starColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double cy = size.height / 2;
    final double cx = size.width / 2;
    const double gap = 14;

    Shader fade(Offset from, Offset to, bool reverse) {
      return LinearGradient(
        colors: reverse
            ? <Color>[lineColor, lineColor.withValues(alpha: 0)]
            : <Color>[lineColor.withValues(alpha: 0), lineColor],
      ).createShader(Rect.fromPoints(from, to));
    }

    final Paint left = Paint()
      ..strokeWidth = 1
      ..shader = fade(Offset(0, cy), Offset(cx - gap, cy), false);
    final Paint right = Paint()
      ..strokeWidth = 1
      ..shader = fade(Offset(cx + gap, cy), Offset(size.width, cy), true);
    canvas.drawLine(Offset(0, cy), Offset(cx - gap, cy), left);
    canvas.drawLine(Offset(cx + gap, cy), Offset(size.width, cy), right);

    canvas.save();
    canvas.translate(cx, cy);
    canvas.drawPath(
      khatamPath(6),
      Paint()
        ..color = starColor
        ..style = PaintingStyle.fill,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OrnamentPainter old) =>
      old.lineColor != lineColor || old.starColor != starColor;
}

/// Thin line with a small 8-point star in the middle.
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key, this.width, this.height = 14});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _OrnamentPainter(
            lineColor: context.borderColor,
            starColor: context.saffron,
          ),
        ),
      ),
    );
  }
}
