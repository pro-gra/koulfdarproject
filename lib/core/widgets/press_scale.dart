import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_ext.dart';

/// Wraps [child] with a soft press-scale and a tap handler. Honours the
/// system "reduce motion" setting.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.semanticLabel,
    this.enabled = true,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final String? semanticLabel;
  final bool enabled;
  final HitTestBehavior behavior;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool value) {
    if (_down != value && mounted) {
      setState(() => _down = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool active = widget.enabled && widget.onTap != null;
    final bool shrink = _down && !context.reduceMotion;

    Widget result = AnimatedScale(
      scale: shrink ? widget.scale : 1,
      duration: AppMotion.fast,
      curve: Curves.easeOut,
      child: widget.child,
    );

    result = GestureDetector(
      behavior: widget.behavior,
      onTapDown: active ? (_) => _set(true) : null,
      onTapUp: active ? (_) => _set(false) : null,
      onTapCancel: active ? () => _set(false) : null,
      onTap: active ? widget.onTap : null,
      onLongPress: active ? widget.onLongPress : null,
      child: result,
    );

    if (active || widget.semanticLabel != null) {
      result = Semantics(
        button: active,
        enabled: active,
        label: widget.semanticLabel,
        child: result,
      );
    }
    return result;
  }
}
