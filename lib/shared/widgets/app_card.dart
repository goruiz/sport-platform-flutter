import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// La tarjeta base de la app: superficie con borde fino y una sombra suave. Si recibe [onTap] se puede tocar (con su
/// efecto de pulsación) y si recibe [accent] se tiñe de ese color para destacarla (un aviso, una invitación).
class AppCard extends StatelessWidget {
  static const double _accentFillOpacity = 0.14;
  static const double _accentBorderOpacity = 0.45;

  final Widget child;
  final VoidCallback? onTap;
  final Color? accent;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.accent,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accentColor = accent;
    final radius = BorderRadius.circular(AppRadius.lg);
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: accentColor == null ? palette.surface : accentColor.withValues(alpha: _accentFillOpacity),
          borderRadius: radius,
          border: Border.all(color: accentColor == null ? palette.line : accentColor.withValues(alpha: _accentBorderOpacity)),
          boxShadow: palette.shadowSmall,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
