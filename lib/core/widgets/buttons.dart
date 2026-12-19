import 'package:flutter/material.dart';

import '../localization/l10n_ext.dart';
import '../theme/app_radii.dart';
import '../theme/theme_ext.dart';
import 'press_scale.dart';

enum AppButtonVariant { primary, secondary, tonal, ghost, danger }

/// The one button style of the app. 54dp tall (48dp when [compact]).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.scheme;
    final bool enabled = onPressed != null && !loading;

    Color background;
    Color foreground;
    BorderSide? border;
    switch (variant) {
      case AppButtonVariant.primary:
        background = scheme.primary;
        foreground = scheme.onPrimary;
      case AppButtonVariant.secondary:
        background = Colors.transparent;
        foreground = context.inkPrimary;
        border = BorderSide(color: scheme.outline);
      case AppButtonVariant.tonal:
        background = scheme.primaryContainer;
        foreground = scheme.onPrimaryContainer;
      case AppButtonVariant.ghost:
        background = Colors.transparent;
        foreground = context.inkPrimary;
      case AppButtonVariant.danger:
        background = scheme.errorContainer;
        foreground = scheme.onErrorContainer;
    }

    if (!enabled && !loading) {
      foreground = scheme.onSurface.withValues(alpha: 0.38);
      if (variant == AppButtonVariant.primary ||
          variant == AppButtonVariant.tonal ||
          variant == AppButtonVariant.danger) {
        background = scheme.onSurface.withValues(alpha: 0.10);
      }
    }

    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (loading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: foreground,
            ),
          )
        else if (icon != null)
          Icon(icon, size: 20, color: foreground),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelLarge?.copyWith(
              color: foreground,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );

    return PressScale(
      onTap: enabled ? onPressed : null,
      child: Container(
        height: compact ? 48 : 54,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: border == null ? null : Border.fromBorderSide(border),
        ),
        child: content,
      ),
    );
  }
}

/// Round icon button with a 48dp hit area.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.filled = true,
    this.size = 44,
    this.badge = 0,
    this.color,
    this.background,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final bool filled;
  final double size;
  final int badge;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final Color fg = color ?? context.scheme.onSurface;
    final Color bg = background ??
        (filled ? context.cardColor : Colors.transparent);

    return PressScale(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: filled && background == null
                      ? Border.all(color: context.borderColor)
                      : null,
                ),
                child: Icon(icon, size: 22, color: fg),
              ),
              if (badge > 0)
                PositionedDirectional(
                  top: -2,
                  end: -2,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.scheme.primary,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: context.pageColor, width: 1.5),
                    ),
                    child: Text(
                      badge > 9 ? '9+' : '$badge',
                      style: context.text.labelSmall?.copyWith(
                        color: context.scheme.onPrimary,
                        fontSize: 10,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Back arrow that mirrors itself in RTL.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed, this.onImage = false});

  final VoidCallback? onPressed;

  /// Use a translucent backdrop so it stays readable over photos.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: Icons.arrow_back_rounded,
      semanticLabel: context.l10n.semBack,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      background: onImage ? Colors.white.withValues(alpha: 0.92) : null,
      color: onImage ? const Color(0xFF2A2420) : null,
    );
  }
}

/// Header row used at the top of non-scrolling pages.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = true,
    this.actions = const <Widget>[],
    this.onBack,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
      child: Row(
        children: <Widget>[
          if (showBack)
            AppBackButton(onPressed: onBack)
          else
            const SizedBox(width: 8),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.headlineSmall,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.mutedColor,
                    ),
                  ),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}
