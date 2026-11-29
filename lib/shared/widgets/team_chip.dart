import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/tap_area.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';

/// El chip del equipo activo: su escudo, su nombre y una flecha que dice que se puede cambiar. Va en la cabecera de las
/// pantallas que dependen del equipo; sobre una cabecera verde ([onHero]) se pinta con el velo claro de la cabecera.
/// Solo dibuja y avisa: quien lo usa abre la hoja para elegir otro equipo.
class TeamChip extends StatelessWidget {
  static const double _maxWidth = 206;
  static const double _arrowSize = 16;

  final String teamName;
  final String? logoUrl;
  final VoidCallback onTap;

  /// Lo que lee un lector de pantalla: «Equipo activo: Los Tigres».
  final String semanticLabel;
  final bool onHero;

  const TeamChip({
    super.key,
    required this.teamName,
    this.logoUrl,
    required this.onTap,
    required this.semanticLabel,
    this.onHero = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textColor = onHero ? palette.onHero : palette.ink;
    final chip = Material(
      color: onHero ? palette.heroVeil : palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: onHero ? palette.heroLine : palette.line2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth, minHeight: AppSizes.teamChip),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.tight, 0, AppSpacing.snug, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TeamCrest(name: teamName, logoUrl: logoUrl, size: AppSizes.crestRow),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    teamName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.secondary.copyWith(color: textColor, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(Icons.keyboard_arrow_down, size: _arrowSize, color: onHero ? palette.onHero2 : palette.ink3),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: TapArea(onTap: onTap, child: chip)),
    );
  }
}
