import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Builds an 8-pointed star (khatam) centred on the origin.
/// Two overlapping squares: outer tips at radius [outer], inner joins at
/// 0.7654 of it.
Path khatamPath(double outer) {
  final double inner = outer * 0.7654;
  final Path path = Path();
  for (int i = 0; i < 16; i++) {
    final double radius = i.isEven ? outer : inner;
    final double angle = -math.pi / 2 + i * math.pi / 8;
    final double x = math.cos(angle) * radius;
    final double y = math.sin(angle) * radius;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  return path;
}

/// Tiled zellige pattern: 8-point stars joined tip to tip, with small
/// diamonds in the gaps.
class ZelligePainter extends CustomPainter {
  const ZelligePainter({
    required this.color,
    this.cell = 48,
    this.strokeWidth = 1,
    this.diamondColor,
  });

  final Color color;
  final double cell;
  final double strokeWidth;

  /// Optional fill for the diamonds between stars.
  final Color? diamondColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;
    final Paint? fill = diamondColor == null
        ? null
        : (Paint()
          ..color = diamondColor!
          ..style = PaintingStyle.fill);

    final Path star = khatamPath(cell / 2);
    final double d = cell * 0.17;
    final Path diamond = Path()
      ..moveTo(0, -d)
      ..lineTo(d, 0)
      ..lineTo(0, d)
      ..lineTo(-d, 0)
      ..close();

    final int cols = (size.width / cell).ceil() + 1;
    final int rows = (size.height / cell).ceil() + 1;
    for (int r = 0; r <= rows; r++) {
      for (int c = 0; c <= cols; c++) {
        canvas.save();
        canvas.translate(c * cell, r * cell);
        canvas.drawPath(star, line);
        canvas.restore();

        canvas.save();
        canvas.translate((c + 0.5) * cell, (r + 0.5) * cell);
        if (fill != null) {
          canvas.drawPath(diamond, fill);
        }
        canvas.drawPath(diamond, line);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant ZelligePainter old) =>
      old.color != color ||
      old.cell != cell ||
      old.strokeWidth != strokeWidth ||
      old.diamondColor != diamondColor;
}

/// Lays a zellige pattern behind [child]. The pattern never takes pointer
/// events and can fade out towards the bottom.
class ZelligeBackground extends StatelessWidget {
  const ZelligeBackground({
    super.key,
    required this.color,
    this.child,
    this.cell = 48,
    this.strokeWidth = 1,
    this.diamondColor,
    this.fadeBottom = false,
    this.fadeTop = false,
  });

  final Color color;
  final Widget? child;
  final double cell;
  final double strokeWidth;
  final Color? diamondColor;
  final bool fadeBottom;
  final bool fadeTop;

  @override
  Widget build(BuildContext context) {
    Widget pattern = RepaintBoundary(
      child: CustomPaint(
        painter: ZelligePainter(
          color: color,
          cell: cell,
          strokeWidth: strokeWidth,
          diamondColor: diamondColor,
        ),
        size: Size.infinite,
      ),
    );

    if (fadeBottom || fadeTop) {
      pattern = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (Rect bounds) => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            fadeTop ? Colors.transparent : Colors.white,
            Colors.white,
            fadeBottom ? Colors.transparent : Colors.white,
          ],
          stops: const <double>[0, 0.5, 1],
        ).createShader(bounds),
        child: pattern,
      );
    }

    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        Positioned.fill(child: IgnorePointer(child: pattern)),
        if (child != null) child!,
      ],
    );
  }
}
