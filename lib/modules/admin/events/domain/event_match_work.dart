import 'package:sport_platform/modules/admin/events/domain/event_match_group.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Reglas de tiempo de un partido para contar el avance de un evento. Deben coincidir con las del backend
/// (`MatchTimingService`): el reloj es el del teléfono, pero quien decide es el backend.

/// El partido ya empezó: pasó su hora. Uno aplazado nunca se jugó, así que no cuenta como empezado hasta reprogramarlo.
bool hasMatchStarted(MatchModel match, DateTime now) => !match.matchDate.isAfter(now) && match.status != MatchStatus.postponed;

/// El partido ya terminó (su hora más lo que dura y el descanso, desde ese mismo minuto). Falso mientras el backend no diga
/// cuándo termina.
bool hasMatchEnded(MatchModel match, DateTime now) {
  final endsAt = match.endsAt;
  return endsAt != null && !endsAt.isAfter(now);
}

/// Uno aplazado, suspendido o cancelado no tiene resultado que esperar: no se jugó, o no completo.
bool canHaveResult(MatchStatus status) =>
    status != MatchStatus.postponed && status != MatchStatus.suspended && status != MatchStatus.cancelled;

/// Qué falta hacer con un partido: uno que no puede tener resultado está en pausa, pase lo que pase con sus fechas.
EventMatchGroup eventMatchGroupOf(MatchModel match, DateTime now) {
  if (!canHaveResult(match.status)) {
    return match.status == MatchStatus.postponed ? EventMatchGroup.postponed : EventMatchGroup.cancelled;
  }
  if (match.hasScore) return EventMatchGroup.played;
  return hasMatchEnded(match, now) ? EventMatchGroup.toRecord : EventMatchGroup.toPlay;
}
