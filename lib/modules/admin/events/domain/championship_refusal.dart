import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/championship_action.dart';

/// Los motivos con que el backend rechaza una acción del campeonato (o la generación del calendario). El código es suyo y el
/// texto es nuestro. Unos son una [ChampionshipAction] (lo que faltaba hacer: «hay partidos sin resultado») y otros son
/// errores propios (`ChampionshipError`), pero llegan igual, en `message`.
enum ChampionshipRefusal {
  noFormat('NO_FORMAT', LocaleKeys.admin_championship_refusals_no_format),
  notEnoughTeams('NOT_ENOUGH_TEAMS', LocaleKeys.admin_championship_refusals_not_enough_teams),
  generateCalendar('GENERATE_CALENDAR', LocaleKeys.admin_championship_refusals_generate_calendar),
  generateRound('GENERATE_ROUND', LocaleKeys.admin_championship_refusals_generate_round),
  waitingResults('WAITING_RESULTS', LocaleKeys.admin_championship_refusals_waiting_results),
  needsTiebreak('NEEDS_TIEBREAK', LocaleKeys.admin_championship_refusals_needs_tiebreak),
  finished('FINISHED', LocaleKeys.admin_championship_refusals_finished),
  scheduleConfigRequired('SCHEDULE_CONFIG_REQUIRED', LocaleKeys.admin_championship_refusals_schedule_config_required),
  groupsNotDrawn('GROUPS_NOT_DRAWN', LocaleKeys.admin_championship_refusals_groups_not_drawn),
  groupsAlreadyGenerated('GROUPS_ALREADY_GENERATED', LocaleKeys.admin_championship_refusals_groups_already_generated),
  formatHasNoGroups('FORMAT_HAS_NO_GROUPS', LocaleKeys.admin_championship_refusals_format_has_no_groups),
  notAnEliminationMatch('NOT_AN_ELIMINATION_MATCH', LocaleKeys.admin_championship_refusals_not_an_elimination_match),
  tieNotLevel('TIE_NOT_LEVEL', LocaleKeys.admin_championship_refusals_tie_not_level),
  teamNotInTie('TEAM_NOT_IN_TIE', LocaleKeys.admin_championship_refusals_team_not_in_tie),
  notTheDecidingMatch('NOT_THE_DECIDING_MATCH', LocaleKeys.admin_championship_refusals_not_the_deciding_match),

  /// Los complejos del evento no tienen canchas: no hay dónde programar los partidos.
  eventComplexesWithoutCourts('EVENT_COMPLEXES_WITHOUT_COURTS', LocaleKeys.admin_championship_refusals_event_complexes_without_courts);

  const ChampionshipRefusal(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;

  /// El motivo que dice [code]; null si no es uno de los conocidos (un texto libre del backend, un 403 sin código…).
  static ChampionshipRefusal? fromCode(String? code) {
    for (final refusal in values) {
      if (refusal.apiCode == code) return refusal;
    }
    return null;
  }

  /// El rechazo equivalente a lo que faltaba hacer; el compilador avisa si el backend suma una acción nueva.
  static ChampionshipRefusal fromAction(ChampionshipAction action) => switch (action) {
        ChampionshipAction.noFormat => noFormat,
        ChampionshipAction.notEnoughTeams => notEnoughTeams,
        ChampionshipAction.generateCalendar => generateCalendar,
        ChampionshipAction.generateRound => generateRound,
        ChampionshipAction.waitingResults => waitingResults,
        ChampionshipAction.needsTiebreak => needsTiebreak,
        ChampionshipAction.finished => finished,
      };
}
