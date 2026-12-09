import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Lo que separa a dos equipos con los mismos puntos (`TiebreakerCriterion` del backend). Un formato los lista por prioridad.
enum TiebreakerCriterion {
  goalDifference('GOAL_DIFFERENCE', LocaleKeys.admin_event_formats_tiebreakers_goal_difference),
  goalsFor('GOALS_FOR', LocaleKeys.admin_event_formats_tiebreakers_goals_for),
  wins('WINS', LocaleKeys.admin_event_formats_tiebreakers_wins),
  headToHead('HEAD_TO_HEAD', LocaleKeys.admin_event_formats_tiebreakers_head_to_head),

  /// La suma de los puntos de los rivales que enfrentó (Buchholz), el desempate habitual del sistema suizo.
  opponentsPoints('OPPONENTS_POINTS', LocaleKeys.admin_event_formats_tiebreakers_opponents_points);

  const TiebreakerCriterion(this.apiValue, this.nameKey);

  final String apiValue;
  final String nameKey;

  /// Con lo que arranca un formato nuevo; también es como la tabla del backend ordena hoy a los equipos.
  static const List<TiebreakerCriterion> defaults = [goalDifference, goalsFor];

  /// Null para un criterio que esta versión no conoce.
  static TiebreakerCriterion? fromApi(String? value) {
    for (final criterion in values) {
      if (criterion.apiValue == value) return criterion;
    }
    return null;
  }
}

/// A dónde va un criterio en la lista de prioridad; el valor es cuántos lugares se mueve.
enum TiebreakerMove {
  earlier(-1),
  later(1);

  const TiebreakerMove(this.offset);

  final int offset;
}
