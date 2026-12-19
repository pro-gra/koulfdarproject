import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../localization/l10n_ext.dart';
import '../theme/app_radii.dart';
import '../theme/theme_ext.dart';
import '../utils/format.dart';
import 'press_scale.dart';

/// "45 MAD" with tabular figures in the brand colour.
class PriceTag extends StatelessWidget {
  const PriceTag({super.key, required this.amount, this.large = false});

  final int amount;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final TextStyle? base = large ? context.text.titleLarge : context.text.titleSmall;
    return Text(
      formatPrice(context, amount),
      style: base?.copyWith(
        color: context.inkPrimary,
        fontWeight: FontWeight.w800,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
  }
}

/// − 2 + control. Buttons are 48dp tall, the pill is 44dp wide per side.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 20,
    this.compact = false,
  });

  final int value;
  final ValueChanged<int> onChanged;

  /// Lowest value the minus button can reach. Use 0 to allow removal.
  final int min;
  final int max;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double h = compact ? 40 : 48;
    return Container(
      height: h,
      decoration: BoxDecoration(
        color: context.softFill,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: Icons.remove_rounded,
            label: context.l10n.semDecrease,
            enabled: value > min,
            size: h,
            onTap: () => onChanged(value - 1),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: context.text.titleMedium?.copyWith(
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            label: context.l10n.semIncrease,
            enabled: value < max,
            size: h,
            onTap: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.size,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: enabled ? onTap : null,
      scale: 0.85,
      semanticLabel: label,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(
          icon,
          size: 20,
          color: enabled
              ? context.scheme.onSurface
              : context.mutedColor.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
