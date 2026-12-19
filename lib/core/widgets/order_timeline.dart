import 'package:flutter/material.dart';

import '../../data/models/order.dart';
import '../localization/l10n_ext.dart';
import '../theme/theme_ext.dart';
import '../utils/format.dart';
import '../utils/labels.dart';

/// Vertical timeline of an order's progress. Cancelled or declined orders
/// show only the request and the final (red) step.
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.order});

  final Order order;

  DateTime? _timeOf(OrderStatus s) {
    for (final OrderEvent e in order.history) {
      if (e.status == s) {
        return e.at;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bool failed = order.status.isCancelledOrDeclined;
    final List<OrderStatus> steps = failed
        ? <OrderStatus>[OrderStatus.requested, order.status]
        : OrderStatusX.happyPath;
    final int current = failed ? steps.length - 1 : steps.indexOf(order.status);
    final bool finished = order.status == OrderStatus.completed;

    return Column(
      children: <Widget>[
        for (int i = 0; i < steps.length; i++)
          _TimelineStep(
            label: steps[i].label(context.l10n),
            time: _timeOf(steps[i]),
            done: i < current || (i == current && finished),
            current: i == current && !finished && !failed,
            failed: failed && i == current,
            last: i == steps.length - 1,
          ),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.time,
    required this.done,
    required this.current,
    required this.failed,
    required this.last,
  });

  final String label;
  final DateTime? time;
  final bool done;
  final bool current;
  final bool failed;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.scheme;
    final Color active = failed ? scheme.error : context.successColor;

    Widget dot;
    if (failed) {
      dot = _Dot(
        fill: scheme.error,
        border: scheme.error,
        child: Icon(Icons.close_rounded, size: 16, color: scheme.onError),
      );
    } else if (done) {
      dot = _Dot(
        fill: active,
        border: active,
        child: Icon(
          Icons.check_rounded,
          size: 16,
          color: context.isDark ? const Color(0xFF073B2A) : Colors.white,
        ),
      );
    } else if (current) {
      dot = _Dot(
        fill: context.orangeTint,
        border: scheme.primary,
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
          ),
        ),
      );
    } else {
      dot = _Dot(fill: Colors.transparent, border: context.borderColor);
    }

    final bool muted = !done && !current && !failed;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 28,
            child: Column(
              children: <Widget>[
                dot,
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: done ? active : context.borderColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 22, top: 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: context.text.titleSmall?.copyWith(
                      color: muted ? context.mutedColor : scheme.onSurface,
                      fontWeight:
                          current || failed ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  if (time != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        formatSlot(context, time!),
                        style: context.text.bodySmall?.copyWith(
                          color: context.mutedColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.fill, required this.border, this.child});

  final Color fill;
  final Color border;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 2),
      ),
      child: child,
    );
  }
}
