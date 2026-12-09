import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/match_stage.dart';
import 'package:sport_platform/modules/events/shared/presentation/utils/championship_labels.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';

/// Una clave de traducción con los valores de sus `{}`.
typedef StageLabel = ({String key, Map<String, String> args});

/// Dónde cae un partido en el campeonato, en una línea corta para la lista («Jornada 3», «Grupo B · Jornada 1», «Tercer
/// puesto»…). Null para un partido sin etapa (creado a mano) o de una que esta versión de la app no conoce: no hay nada que
/// decir de él.
StageLabel? describeMatchStage(MatchModel match) {
  final stage = MatchStage.fromApi(match.stage);
  final round = '${match.roundNumber ?? 1}';
  return switch (stage) {
    MatchStage.league => match.roundNumber == null ? null : (key: LocaleKeys.admin_event_matches_stage_league_matchday, args: {'round': round}),
    MatchStage.group => (
        key: LocaleKeys.admin_event_matches_stage_group_matchday,
        args: {'group': groupLetter(match.groupNumber ?? 0), 'round': round},
      ),
    MatchStage.swiss => (key: LocaleKeys.admin_event_matches_stage_swiss_round, args: {'round': round}),
    MatchStage.knockout => _withLeg(LocaleKeys.admin_event_matches_stage_knockout, LocaleKeys.admin_event_matches_stage_knockout_leg, match),
    MatchStage.thirdPlace => _withLeg(LocaleKeys.admin_event_matches_stage_third_place, LocaleKeys.admin_event_matches_stage_third_place_leg, match),
    MatchStage.winners => _withLeg(LocaleKeys.admin_event_matches_stage_winners, LocaleKeys.admin_event_matches_stage_winners_leg, match),
    MatchStage.losers => _withLeg(LocaleKeys.admin_event_matches_stage_losers, LocaleKeys.admin_event_matches_stage_losers_leg, match),
    MatchStage.grandFinal => _withLeg(LocaleKeys.admin_event_matches_stage_grand_final, LocaleKeys.admin_event_matches_stage_grand_final_leg, match),
    null => null,
  };
}

/// Un cruce de ida y vuelta suma qué partido es: su texto con «_leg» lleva un `{leg}` más.
StageLabel _withLeg(String plainKey, String legKey, MatchModel match) {
  final round = '${match.roundNumber ?? 1}';
  final leg = match.legNumber;
  return leg == null ? (key: plainKey, args: {'round': round}) : (key: legKey, args: {'round': round, 'leg': '$leg'});
}
