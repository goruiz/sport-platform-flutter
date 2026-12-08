import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/matches/data/models/match_event_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Lo que cuenta una fila de partido en cada momento. Funciones puras: el reloj entra por parámetro.

/// Cómo se ve un partido en una lista: por jugar, en juego o terminado.
enum MatchRowPhase { upcoming, live, finished }

/// En qué momento está [match]: en vivo si el backend lo dice, terminado si tiene marcador y, si no, por jugar.
MatchRowPhase matchRowPhaseOf(MatchModel match) {
  if (match.status == MatchStatus.inProgress) return MatchRowPhase.live;
  if (match.hasScore) return MatchRowPhase.finished;
  return MatchRowPhase.upcoming;
}

enum MatchSide { home, away }

/// El lado que perdió un partido con resultado; null si empataron o aún no hay marcador. Su fila se atenúa.
MatchSide? losingSideOf(MatchModel match) {
  final home = match.homeScore;
  final away = match.awayScore;
  if (home == null || away == null || home == away) return null;
  return home > away ? MatchSide.away : MatchSide.home;
}

/// La tanda de penales de [match] lista para traducir (la clave y sus argumentos), o null si el partido no se definió así.
/// Los penales no cambian el marcador (`2 – 2` sigue siendo un empate), por eso se dicen aparte.
({String key, Map<String, String> args})? penaltyShootoutOf(MatchModel match) {
  if (!match.hasPenaltyShootout) return null;
  return (
    key: LocaleKeys.match_row_penalties,
    args: {'home': '${match.homePenaltyScore}', 'away': '${match.awayPenaltyScore}'},
  );
}

/// El partido es hoy según [now] (solo cuenta el día, no la hora).
bool isMatchToday(MatchModel match, DateTime now) {
  final day = match.matchDate;
  return day.year == now.year && day.month == now.month && day.day == now.day;
}

/// Cuánto falta para que empiece un partido, ya repartido en días, horas y minutos (los segundos no cuentan).
class MatchCountdown {
  final int days;
  final int hours;
  final int minutes;

  const MatchCountdown({required this.days, required this.hours, required this.minutes});

  static const int _minutesPerHour = 60;
  static const int _minutesPerDay = 24 * _minutesPerHour;

  /// Lo que falta desde [now] hasta [start]; un partido que ya empezó no falta nada.
  factory MatchCountdown.until(DateTime start, DateTime now) {
    final total = start.difference(now).inMinutes;
    final remaining = total < 0 ? 0 : total;
    return MatchCountdown(
      days: remaining ~/ _minutesPerDay,
      hours: (remaining % _minutesPerDay) ~/ _minutesPerHour,
      minutes: remaining % _minutesPerHour,
    );
  }

  /// La clave de traducción y los argumentos de lo que se escribe: «3 d 20 h» si falta un día o más, «5 h 12 min» si faltan
  /// horas y «12 min» si solo faltan minutos.
  ({String key, Map<String, String> args}) get description {
    if (days > 0) {
      return (key: LocaleKeys.match_ticket_days_hours, args: {'days': '$days', 'hours': '$hours'});
    }
    if (hours > 0) {
      return (key: LocaleKeys.match_ticket_hours_minutes, args: {'hours': '$hours', 'minutes': '$minutes'});
    }
    return (key: LocaleKeys.match_ticket_minutes, args: {'minutes': '$minutes'});
  }
}

/// A qué lado de la cronología va un evento de partido: los del local a la izquierda y los del visitante a la derecha.
enum TimelineSide { home, away }

/// El lado de [event] en la cronología de [match]. Un evento de un equipo que no es el local va a la derecha.
TimelineSide timelineSideOf(MatchEventModel event, MatchModel match) =>
    event.teamId == match.homeTeamId ? TimelineSide.home : TimelineSide.away;
