import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza una petición de un partido (`MatchError`): el texto es nuestro, el código es suyo.
enum MatchErrorCode {
  resultBeforeMatchEnd('RESULT_BEFORE_MATCH_END', LocaleKeys.admin_event_matches_errors_result_before_match_end),
  matchAlreadyStarted('MATCH_ALREADY_STARTED', LocaleKeys.admin_event_matches_errors_match_already_started),

  // Las reglas de partidos de la organización (Configuración) que un resultado puede romper.
  drawNotAllowed('DRAW_NOT_ALLOWED', LocaleKeys.admin_event_matches_errors_draw_not_allowed),
  penaltiesNotEnabled('PENALTIES_NOT_ENABLED', LocaleKeys.admin_event_matches_errors_penalties_not_enabled),
  penaltiesIncomplete('PENALTIES_INCOMPLETE', LocaleKeys.admin_event_matches_errors_penalties_incomplete),
  invalidPenaltyScore('INVALID_PENALTY_SCORE', LocaleKeys.admin_event_matches_errors_invalid_penalty_score),
  penaltiesRequireLevelResult('PENALTIES_REQUIRE_LEVEL_RESULT', LocaleKeys.admin_event_matches_errors_penalties_require_level_result),
  penaltiesMustDecide('PENALTIES_MUST_DECIDE', LocaleKeys.admin_event_matches_errors_penalties_must_decide),

  /// Solo quien creó el evento (o un administrador) puede cambiar sus partidos.
  notTheCreator('NOT_THE_CREATOR', LocaleKeys.admin_event_matches_errors_not_the_creator);

  const MatchErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}

/// Los motivos con que el backend rechaza un evento de partido (`MatchEventError`).
enum MatchEventErrorCode {
  invalidEventType('INVALID_EVENT_TYPE', LocaleKeys.admin_event_matches_events_errors_invalid_event_type),
  teamNotInMatch('TEAM_NOT_IN_MATCH', LocaleKeys.admin_event_matches_events_errors_team_not_in_match),
  playerNotInTeam('PLAYER_NOT_IN_TEAM', LocaleKeys.admin_event_matches_events_errors_player_not_in_team),

  /// Un cambio tiene que decir qué jugador sale, y no puede ser el que entra.
  replacedPlayerRequired('REPLACED_PLAYER_REQUIRED', LocaleKeys.admin_event_matches_events_errors_replaced_player_required),
  replacedPlayerSameAsPlayer('REPLACED_PLAYER_SAME_AS_PLAYER', LocaleKeys.admin_event_matches_events_errors_replaced_player_same),

  /// El equipo ya hizo los cambios que la Configuración permite en un partido.
  substitutionLimitReached('SUBSTITUTION_LIMIT_REACHED', LocaleKeys.admin_event_matches_events_errors_substitution_limit),

  // La categoría del equipo no admite al jugador (su género o su edad): no puede jugar, así que no se le registra nada.
  categoryGenderNotAllowed('CATEGORY_GENDER_NOT_ALLOWED', LocaleKeys.admin_event_matches_events_errors_category_gender_not_allowed),
  categoryGenderRequired('CATEGORY_GENDER_REQUIRED', LocaleKeys.admin_event_matches_events_errors_category_gender_required),
  categoryBirthDateRequired('CATEGORY_BIRTH_DATE_REQUIRED', LocaleKeys.admin_event_matches_events_errors_category_birth_date_required),
  categoryTooYoung('CATEGORY_TOO_YOUNG', LocaleKeys.admin_event_matches_events_errors_category_too_young),
  categoryTooOld('CATEGORY_TOO_OLD', LocaleKeys.admin_event_matches_events_errors_category_too_old),
  notTheCreator('NOT_THE_CREATOR', LocaleKeys.admin_event_matches_errors_not_the_creator);

  const MatchEventErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}
