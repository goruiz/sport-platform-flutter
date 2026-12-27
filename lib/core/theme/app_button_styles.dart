import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_palette.dart';

/// Los estilos de botón que el tema no da por defecto.
class AppButtonStyles {
  /// La acción suave: el verde de acción en versión clara (fondo de acción suave y texto de acción), para la acción de un estado
  /// vacío («Ver todos los torneos») que no debe competir con el botón principal. Mide lo mismo que cualquier botón del tema.
  static ButtonStyle soft(AppPalette palette) => FilledButton.styleFrom(
        backgroundColor: palette.actionSoft,
        foregroundColor: palette.actionInk,
      );
}
