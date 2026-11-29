import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_colors.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Lo que hizo un jugador en un partido (`MatchEventType` del backend): una línea de su cronología.
enum MatchEventType {
  goal('GOAL', Icons.sports_soccer, StatusTone.ok),
  assist('ASSIST', Icons.compare_arrows, StatusTone.info),
  yellowCard('YELLOW_CARD', Icons.square_rounded, StatusTone.warn, cardColor: AppColors.cardYellow),
  redCard('RED_CARD', Icons.square_rounded, StatusTone.live, cardColor: AppColors.cardRed),
  foul('FOUL', Icons.front_hand_outlined, StatusTone.warn),

  /// Un cambio: entra el jugador de la línea y sale [MatchEventModel.replacedPlayerName]. No suma a las estadísticas de nadie.
  substitution('SUBSTITUTION', Icons.swap_vert, StatusTone.info);

  const MatchEventType(this.apiValue, this.icon, this.tone, {this.cardColor});

  final String apiValue;
  final IconData icon;
  final StatusTone tone;

  /// Las tarjetas del árbitro se reconocen por su color propio en claro y en oscuro; el resto toma el de su [tone].
  final Color? cardColor;

  /// El color del icono de esta línea en el modo de [palette].
  Color colorIn(AppPalette palette) => cardColor ?? palette.inkOf(tone);

  /// Null si el backend trae un tipo que esta versión de la app no conoce.
  static MatchEventType? fromApi(String? value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }

  String get translationKey => 'match_events.types.$apiValue';
}
