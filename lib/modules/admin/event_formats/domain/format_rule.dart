import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_structure.dart';

/// Los márgenes de un número, repetidos del backend (`@Min` y `@Max`): si uno cambia, cambia el otro.
class RuleLimits {
  final int min;
  final int max;

  const RuleLimits(this.min, this.max);

  bool contains(int value) => value >= min && value <= max;

  static const points = RuleLimits(0, 10);
  static const swissRounds = RuleLimits(2, 20);
  static const groupCount = RuleLimits(2, 16);
  static const teamsAdvancingPerGroup = RuleLimits(1, 8);
  static const playoffTeams = RuleLimits(2, 64);
}

/// Cada regla de un formato, con el nombre que usa el backend en peticiones, respuestas y errores de validación. Se declaran
/// en el orden en que las muestra el formulario. [limits] es null en las que no son un número.
enum FormatRule {
  roundTrip('roundTrip', LocaleKeys.admin_event_formats_form_fields_round_trip),
  swissRounds('swissRounds', LocaleKeys.admin_event_formats_form_fields_swiss_rounds, limits: RuleLimits.swissRounds),
  pointsForWin('pointsForWin', LocaleKeys.admin_event_formats_form_fields_points_for_win, limits: RuleLimits.points),
  pointsForDraw('pointsForDraw', LocaleKeys.admin_event_formats_form_fields_points_for_draw, limits: RuleLimits.points),
  pointsForLoss('pointsForLoss', LocaleKeys.admin_event_formats_form_fields_points_for_loss, limits: RuleLimits.points),
  tiebreakers('tiebreakers', LocaleKeys.admin_event_formats_form_fields_tiebreakers),
  groupCount('groupCount', LocaleKeys.admin_event_formats_form_fields_group_count, limits: RuleLimits.groupCount),
  teamsAdvancingPerGroup(
    'teamsAdvancingPerGroup',
    LocaleKeys.admin_event_formats_form_fields_teams_advancing_per_group,
    limits: RuleLimits.teamsAdvancingPerGroup,
  ),
  playoffTeams('playoffTeams', LocaleKeys.admin_event_formats_form_fields_playoff_teams, limits: RuleLimits.playoffTeams),
  knockoutRoundTrip('knockoutRoundTrip', LocaleKeys.admin_event_formats_form_fields_knockout_round_trip),
  thirdPlaceMatch('thirdPlaceMatch', LocaleKeys.admin_event_formats_form_fields_third_place_match),
  grandFinalReset('grandFinalReset', LocaleKeys.admin_event_formats_form_fields_grand_final_reset);

  const FormatRule(this.apiField, this.labelKey, {this.limits});

  final String apiField;
  final String labelKey;
  final RuleLimits? limits;

  bool get isNumber => limits != null;
}

const List<FormatRule> _pointsTableRules = [
  FormatRule.pointsForWin,
  FormatRule.pointsForDraw,
  FormatRule.pointsForLoss,
  FormatRule.tiebreakers,
];

/// Las reglas que usa cada estructura (la misma tabla que `EventFormatStructure` del backend: **si una cambia, cambia la
/// otra**). Una regla fuera de su estructura se borra al guardar.
const Map<FormatStructure, List<FormatRule>> ruleNamesByStructure = {
  FormatStructure.roundRobin: [FormatRule.roundTrip, ..._pointsTableRules],
  FormatStructure.swiss: [FormatRule.swissRounds, ..._pointsTableRules],
  FormatStructure.knockout: [FormatRule.knockoutRoundTrip, FormatRule.thirdPlaceMatch],
  FormatStructure.doubleElimination: [FormatRule.knockoutRoundTrip, FormatRule.grandFinalReset],
  FormatStructure.groupsKnockout: [
    FormatRule.roundTrip,
    ..._pointsTableRules,
    FormatRule.groupCount,
    FormatRule.teamsAdvancingPerGroup,
    FormatRule.knockoutRoundTrip,
    FormatRule.thirdPlaceMatch,
  ],
  FormatStructure.leagueKnockout: [
    FormatRule.roundTrip,
    ..._pointsTableRules,
    FormatRule.playoffTeams,
    FormatRule.knockoutRoundTrip,
    FormatRule.thirdPlaceMatch,
  ],
  FormatStructure.swissKnockout: [
    FormatRule.swissRounds,
    ..._pointsTableRules,
    FormatRule.playoffTeams,
    FormatRule.knockoutRoundTrip,
    FormatRule.thirdPlaceMatch,
  ],
};

/// Verdadero si la estructura usa la regla. Sin estructura (un formato anterior a las reglas) no se aplica ninguna.
bool isRuleApplicable(FormatStructure? structure, FormatRule rule) =>
    structure != null && ruleNamesByStructure[structure]!.contains(rule);

/// Los puntos bajan de victoria a empate y a derrota, y ganar vale más que perder (backend: `POINTS_ORDER_INVALID`).
bool isPointsOrderValid(int win, int draw, int loss) => win >= draw && draw >= loss && win > loss;
