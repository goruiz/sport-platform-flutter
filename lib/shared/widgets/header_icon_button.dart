import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/shared/widgets/tap_area.dart';

/// Un botón de icono en el encabezado de una pantalla sin cabecera verde (la búsqueda de Torneos): un cuadro sobre la
/// superficie con su borde. Su zona táctil mide al menos 48 px. Sobre una cabecera verde se usa `HeroIconButton`.
class HeaderIconButton extends StatelessWidget {
  static const double _size = 40;

  final IconData icon;

  /// Lo que lee un lector de pantalla («Buscar torneos»).
  final String semanticLabel;
  final VoidCallback onTap;
  final bool isActive;

  const HeaderIconButton({super.key, required this.icon, required this.semanticLabel, required this.onTap, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: isActive,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: TapArea(
          onTap: onTap,
          child: Material(
            color: isActive ? palette.actionSoft : palette.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(color: isActive ? palette.action : palette.line2),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: onTap,
              child: SizedBox(width: _size, height: _size, child: Icon(icon, color: isActive ? palette.actionInk : palette.ink)),
            ),
          ),
        ),
      ),
    );
  }
}
