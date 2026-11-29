import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/brand_header.dart';
import 'package:sport_platform/shared/widgets/tap_area.dart';

/// Un botón de icono sobre una cabecera verde: un cuadro con el velo claro de la cabecera. Con [badgeCount] mayor que 0
/// lleva el contador rojo de lo que está pendiente. Su zona táctil mide al menos 48 px.
class HeroIconButton extends StatelessWidget {
  static const double size = 40;
  static const double _badgeOffset = 6;
  static const double _badgeBorder = 2;

  final IconData icon;

  /// Lo que lee un lector de pantalla («Volver», «Compartir»).
  final String semanticLabel;
  final VoidCallback onTap;
  final int badgeCount;

  const HeroIconButton({super.key, required this.icon, required this.semanticLabel, required this.onTap, this.badgeCount = 0});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: badgeCount > 0 ? '$semanticLabel: $badgeCount' : semanticLabel,
      child: ExcludeSemantics(
        child: TapArea(
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: palette.heroVeil,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  side: BorderSide(color: palette.heroLine),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: onTap,
                  child: SizedBox(width: size, height: size, child: Icon(icon, color: palette.onHero)),
                ),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -_badgeOffset,
                  right: -_badgeOffset,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: AppSizes.countBadge, minHeight: AppSizes.countBadge),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.live,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: BrandHeader.topColor, width: _badgeBorder),
                    ),
                    child: Text('$badgeCount', style: AppTextStyles.micro.copyWith(color: palette.onFill)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
