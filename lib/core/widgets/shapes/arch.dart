import 'package:flutter/material.dart';

/// Pointed horseshoe arch used as an image mask and avatar frame.
Path archPath(Size size, {double shoulder = 0.40}) {
  final double w = size.width;
  final double h = size.height;
  final double sy = h * shoulder;
  final Path p = Path()
    ..moveTo(0, h)
    ..lineTo(0, sy)
    ..cubicTo(0, sy * 0.35, w * 0.34, h * 0.10, w / 2, 0)
    ..cubicTo(w * 0.66, h * 0.10, w, sy * 0.35, w, sy)
    ..lineTo(w, h)
    ..close();
  return p;
}

class ArchClipper extends CustomClipper<Path> {
  const ArchClipper({this.shoulder = 0.40, this.roundBottom = 0});

  final double shoulder;

  /// Optional corner radius for the two bottom corners.
  final double roundBottom;

  @override
  Path getClip(Size size) {
    final Path arch = archPath(size, shoulder: shoulder);
    if (roundBottom <= 0) {
      return arch;
    }
    final Path rounded = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0, 0, size.width, size.height),
          bottomLeft: Radius.circular(roundBottom),
          bottomRight: Radius.circular(roundBottom),
        ),
      );
    return Path.combine(PathOperation.intersect, arch, rounded);
  }

  @override
  bool shouldReclip(covariant ArchClipper old) =>
      old.shoulder != shoulder || old.roundBottom != roundBottom;
}

class _ArchBorderPainter extends CustomPainter {
  const _ArchBorderPainter({
    required this.color,
    required this.width,
    required this.shoulder,
    this.gradient,
  });

  final Color color;
  final double width;
  final double shoulder;
  final Gradient? gradient;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round;
    if (gradient != null) {
      paint.shader = gradient!.createShader(rect);
    } else {
      paint.color = color;
    }
    final Size inset = Size(size.width - width, size.height - width);
    canvas.save();
    canvas.translate(width / 2, width / 2);
    canvas.drawPath(archPath(inset, shoulder: shoulder), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArchBorderPainter old) =>
      old.color != color ||
      old.width != width ||
      old.shoulder != shoulder ||
      old.gradient != gradient;
}

/// Clips [child] to an arch and optionally draws a ring around it.
class ArchFrame extends StatelessWidget {
  const ArchFrame({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.ringColor,
    this.ringWidth = 0,
    this.ringGradient,
    this.shoulder = 0.40,
    this.roundBottom = 0,
  });

  final Widget child;
  final double? width;
  final double? height;
  final Color? ringColor;
  final double ringWidth;
  final Gradient? ringGradient;
  final double shoulder;
  final double roundBottom;

  @override
  Widget build(BuildContext context) {
    final bool hasRing = ringWidth > 0 && (ringColor != null || ringGradient != null);
    final Widget clipped = ClipPath(
      clipper: ArchClipper(shoulder: shoulder, roundBottom: roundBottom),
      child: child,
    );

    final Widget body = hasRing
        ? Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(ringWidth + 1.5),
                child: ClipPath(
                  clipper: ArchClipper(shoulder: shoulder),
                  child: child,
                ),
              ),
              IgnorePointer(
                child: CustomPaint(
                  painter: _ArchBorderPainter(
                    color: ringColor ?? Colors.transparent,
                    width: ringWidth,
                    shoulder: shoulder,
                    gradient: ringGradient,
                  ),
                ),
              ),
            ],
          )
        : clipped;

    if (width == null && height == null) {
      return body;
    }
    return SizedBox(width: width, height: height, child: body);
  }
}
