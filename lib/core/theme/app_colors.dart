import 'package:material_ui/material_ui.dart';

/// Lo que es igual en claro y en oscuro: la marca, el degradado de las cabeceras, los escudos de equipo y las tarjetas del
/// árbitro. Las superficies, el texto y los estados dependen del modo y salen de `AppPalette` (`context.palette`).
class AppColors {
  /// El verde de la marca. Con él se pinta el círculo del logo; para un botón o un elemento activo usa `palette.action`.
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryLight = Color(0xFF4CAF50);

  /// El degradado de las cabeceras: de `backgroundStart` (arriba) a `backgroundEnd` (abajo).
  static const Color backgroundStart = Color(0xFF1B5E20);
  static const Color backgroundEnd = Color(0xFF071407);

  /// La tarjeta amarilla y la roja de un partido, que se reconocen por su color en los dos modos.
  static const Color cardYellow = Color(0xFFF5C400);
  static const Color cardRed = Color(0xFFE53935);

  /// Los matices (0 a 360) de los escudos de equipo y de las iniciales de una persona: cada nombre toma siempre el mismo.
  /// La saturación y la claridad de un escudo salen de [crestBackgroundSaturation], [crestForegroundSaturation] y de
  /// `AppPalette`, que las invierte en oscuro.
  static const List<double> crestPalette = [123, 210, 21, 291, 186, 337, 47, 200];

  static const double crestBackgroundSaturation = 0.45;
  static const double crestForegroundSaturation = 0.55;
}
