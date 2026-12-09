import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/admin/events/domain/match_phase.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Cuándo empieza y cuándo termina un partido. Deben coincidir con `MatchesService`/`MatchTimingService` del backend: el reloj
/// es el del teléfono y el backend es quien decide. El reloj entra por parámetro para poder probarlo.

/// El partido ya empezó: pasó su hora de saque. Desde entonces sus datos quedan fijos y solo cambia su estado (el backend se
/// niega a lo demás). Uno aplazado nunca se jugó, así que no empieza hasta que se reprograma.
bool hasMatchStarted(MatchModel match, DateTime now) => !match.matchDate.isAfter(now) && match.status != MatchStatus.postponed;

/// El partido terminó: su hora de saque más lo que dura jugarlo y el descanso de después (uno de las 10:00 con 60 minutos y un
/// descanso de 15 termina a las 11:15, desde ese mismo minuto). Falso mientras el backend no diga cuándo termina.
bool hasMatchEnded(MatchModel match, DateTime now) {
  final endsAt = match.endsAt;
  return endsAt != null && !endsAt.isAfter(now);
}

/// El resultado puede registrarse: solo cuando el partido terminó. Si el backend no dice cuándo termina no se bloquea nada
/// aquí y él decide.
bool canRecordResult(MatchModel match, DateTime now) => match.endsAt == null || hasMatchEnded(match, now);

/// Dónde está el partido en el tiempo: sin empezar, en juego o terminado.
MatchPhase matchPhaseAt(MatchModel match, DateTime now) {
  if (!hasMatchStarted(match, now)) return MatchPhase.upcoming;
  return hasMatchEnded(match, now) ? MatchPhase.over : MatchPhase.inPlay;
}

/// La hora a la que termina el partido («11:15»); vacío si el backend no la dice.
String formatEndTime(MatchModel match) {
  final endsAt = match.endsAt;
  return endsAt == null ? '' : DateFormatters.time(endsAt);
}
