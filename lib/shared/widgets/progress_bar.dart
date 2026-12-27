import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_palette.dart';

/// Una barra de avance: un carril hundido con el tramo recorrido en el color de acción. [value] va de 0 a 1.
class ProgressBar extends StatelessWidget {
  static const double _height = 8;
  static const double _radius = 4;

  final double value;

  /// Lo que lee un lector de pantalla («45 % del torneo»).
  final String semanticLabel;

  const ProgressBar({super.key, required this.value, required this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fraction = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(fraction * 100).round()}%',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: SizedBox(
            height: _height,
            child: DecoratedBox(
              decoration: BoxDecoration(color: palette.sunken),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: fraction,
                child: DecoratedBox(decoration: BoxDecoration(color: palette.action, borderRadius: BorderRadius.circular(_radius))),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
