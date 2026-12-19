import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/theme_ext.dart';
import 'press_scale.dart';
import 'shapes/ornament_divider.dart';

/// Title with optional subtitle, "See all" action and ornamental divider.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.ornament = false,
    this.padding = const EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.gutter,
    ),
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool ornament;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(title, style: context.text.headlineSmall),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          subtitle!,
                          style: context.text.bodySmall?.copyWith(
                            color: context.mutedColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (actionLabel != null && onAction != null)
                PressScale(
                  onTap: onAction,
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          actionLabel!,
                          style: context.text.labelLarge?.copyWith(
                            color: context.inkPrimary,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: context.inkPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (ornament)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: OrnamentDivider(width: 96),
            ),
        ],
      ),
    );
  }
}
