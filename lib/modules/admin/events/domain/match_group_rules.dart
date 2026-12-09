import 'package:sport_platform/modules/admin/events/domain/event_match_group.dart';
import 'package:sport_platform/modules/admin/events/domain/match_status_rules.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// En qué punto del trabajo del administrador está un partido. Uno que no puede tener resultado (aplazado, suspendido o
/// cancelado) queda en pausa, sean cuales sean sus fechas; el resto está por registrar, por jugar o jugado.
EventMatchGroup matchGroupOf(MatchModel match, {required bool hasEnded}) {
  if (!canHaveResult(match.status)) {
    return match.status == MatchStatus.postponed ? EventMatchGroup.postponed : EventMatchGroup.cancelled;
  }
  if (match.hasScore) return EventMatchGroup.played;
  return hasEnded ? EventMatchGroup.toRecord : EventMatchGroup.toPlay;
}
