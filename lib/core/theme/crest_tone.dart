import 'package:flutter/painting.dart';
import 'package:sport_platform/core/theme/app_colors.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// Los colores de un escudo de equipo (o de las iniciales de una persona): cada nombre toma siempre el mismo matiz, sobre
/// un fondo suave y con el texto del mismo matiz, oscuro en claro y claro en oscuro. Así un equipo se reconoce de un
/// vistazo en cualquier lista de partidos y las iniciales siempre se leen.
class CrestTone {
  final Color background;
  final Color foreground;

  const CrestTone({required this.background, required this.foreground});

  /// El matiz (0 a 360) de [name] entre los de `AppColors.crestPalette`. No se usa `hashCode`: no está garantizado entre
  /// ejecuciones.
  static double hueOf(String name) {
    final sum = name.codeUnits.fold<int>(0, (total, unit) => (total * 31 + unit) & 0x7fffffff);
    return AppColors.crestPalette[sum % AppColors.crestPalette.length];
  }

  /// Los colores del escudo de [name] en el modo de [palette].
  static CrestTone of(String name, AppPalette palette) {
    final hue = hueOf(name);
    return CrestTone(
      background: HSLColor.fromAHSL(1, hue, AppColors.crestBackgroundSaturation, palette.crestBackgroundLightness).toColor(),
      foreground: HSLColor.fromAHSL(1, hue, AppColors.crestForegroundSaturation, palette.crestForegroundLightness).toColor(),
    );
  }
}
