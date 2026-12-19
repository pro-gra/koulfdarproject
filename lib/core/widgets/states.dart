import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../localization/l10n_ext.dart';
import '../theme/theme_ext.dart';
import 'buttons.dart';
import 'shapes/arch.dart';
import 'shapes/zellige.dart';

class _IllustrationPainter extends CustomPainter {
  const _IllustrationPainter({
    required this.archColor,
    required this.starColor,
    required this.bowlColor,
    required this.lineColor,
    required this.error,
  });

  final Color archColor;
  final Color starColor;
  final Color bowlColor;
  final Color lineColor;
  final bool error;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    canvas.drawPath(archPath(size), Paint()..color = archColor);

    canvas.save();
    canvas.translate(w / 2, h * 0.22);
    canvas.drawPath(khatamPath(w * 0.09), Paint()..color = starColor);
    canvas.restore();

    if (error) {
      final Paint stroke = Paint()
        ..color = bowlColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawCircle(Offset(w / 2, h * 0.62), w * 0.2, stroke);
      canvas.drawLine(
        Offset(w / 2, h * 0.55),
        Offset(w / 2, h * 0.64),
        stroke,
      );
      canvas.drawCircle(
        Offset(w / 2, h * 0.70),
        2.6,
        Paint()..color = bowlColor,
      );
      return;
    }

    final Rect bowlRect = Rect.fromCenter(
      center: Offset(w / 2, h * 0.66),
      width: w * 0.56,
      height: w * 0.56,
    );
    canvas.drawPath(
      Path()
        ..addArc(bowlRect, 0, math.pi)
        ..close(),
      Paint()..color = bowlColor,
    );
    canvas.drawLine(
      Offset(w / 2 - w * 0.31, h * 0.66),
      Offset(w / 2 + w * 0.31, h * 0.66),
      Paint()
        ..color = bowlColor
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    final Paint steam = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = -1; i <= 1; i++) {
      final double x = w / 2 + i * w * 0.12;
      canvas.drawPath(
        Path()
          ..moveTo(x, h * 0.60)
          ..quadraticBezierTo(x + w * 0.04, h * 0.54, x, h * 0.49)
          ..quadraticBezierTo(x - w * 0.04, h * 0.44, x, h * 0.39),
        steam,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _IllustrationPainter old) =>
      old.archColor != archColor ||
      old.starColor != starColor ||
      old.bowlColor != bowlColor ||
      old.lineColor != lineColor ||
      old.error != error;
}

class _StateView extends StatelessWidget {
  const _StateView({
    required this.title,
    required this.message,
    required this.error,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final bool error;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ExcludeSemantics(
                child: SizedBox(
                  width: 148,
                  height: 172,
                  child: CustomPaint(
                    painter: _IllustrationPainter(
                      archColor: error ? context.blueTint : context.orangeTint,
                      starColor: context.saffron,
                      bowlColor: error ? context.tileBlue : context.scheme.primary,
                      lineColor: context.saffron,
                      error: error,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.mutedColor,
                ),
              ),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: 20),
                AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  expand: false,
                  compact: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Friendly "nothing here yet" view with an optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _StateView(
      title: title,
      message: message,
      error: false,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

/// Load failure view with a retry button.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, this.onRetry, this.title, this.message});

  final VoidCallback? onRetry;
  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return _StateView(
      title: title ?? context.l10n.errorTitle,
      message: message ?? context.l10n.errorBody,
      error: true,
      actionLabel: onRetry == null ? null : context.l10n.retry,
      onAction: onRetry,
    );
  }
}
