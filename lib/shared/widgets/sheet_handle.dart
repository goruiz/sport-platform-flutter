import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_palette.dart';

/// El asa de una hoja inferior: una rayita que dice que se puede arrastrar para cerrarla.
class SheetHandle extends StatelessWidget {
  static const double _width = 44;
  static const double _height = 5;
  static const double _radius = 3;

  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: _width,
        height: _height,
        decoration: BoxDecoration(
          color: context.palette.line2,
          borderRadius: BorderRadius.circular(_radius),
        ),
      ),
    );
  }
}
