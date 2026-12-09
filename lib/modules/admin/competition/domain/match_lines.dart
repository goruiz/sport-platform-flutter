import 'package:sport_platform/modules/admin/competition/data/models/competition_data.dart';
import 'package:sport_platform/modules/admin/competition/domain/match_progress.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';

/// Un partido listo para dibujar: con los nombres resueltos, su avance y la organización de su evento.
class MatchLine {
  final MatchModel match;
  final String homeTeamName;
  final String awayTeamName;

  /// Null en un partido sin evento o de un evento que quien mira no ve.
  final String? eventName;
  final MatchProgress progress;

  /// La del evento; un partido hereda la organización de su evento. Null: es del propietario.
  final String? organizationId;

  const MatchLine({
    required this.match,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.eventName,
    required this.progress,
    required this.organizationId,
  });
}

/// Los partidos con sus nombres. El nombre de un equipo sale del equipo y, si no se leyó, del que el backend manda en el
/// propio partido; [unknownTeamLabel] es el último recurso.
List<MatchLine> buildMatchLines({required CompetitionData data, required DateTime now, required String unknownTeamLabel}) {
  final teamNames = {for (final team in data.teams) team.id: team.name};
  final eventsById = {for (final event in data.events) event.id: event};
  return [
    for (final match in data.matches)
      MatchLine(
        match: match,
        homeTeamName: teamNames[match.homeTeamId] ?? match.homeTeamName ?? unknownTeamLabel,
        awayTeamName: teamNames[match.awayTeamId] ?? match.awayTeamName ?? unknownTeamLabel,
        eventName: eventsById[match.eventId]?.name ?? match.eventName,
        progress: classifyMatch(match, now),
        organizationId: eventsById[match.eventId]?.organizationId,
      ),
  ];
}

/// Las líneas que cumplen la búsqueda (equipos y evento), el evento elegido y el avance elegido; null en un filtro es «todos».
List<MatchLine> filterMatchLines(List<MatchLine> lines, {String search = '', String? eventId, MatchProgress? progress}) => [
      for (final line in lines)
        if ((eventId == null || line.match.eventId == eventId) &&
            (progress == null || line.progress == progress) &&
            matchesSearch(search, [line.homeTeamName, line.awayTeamName, line.eventName]))
          line,
    ];

/// Cuántas líneas hay de cada avance.
Map<MatchProgress, int> countByProgress(Iterable<MatchLine> lines) {
  final counts = {for (final progress in MatchProgress.values) progress: 0};
  for (final line in lines) {
    counts[line.progress] = counts[line.progress]! + 1;
  }
  return counts;
}

/// Lo que viene (por jugar, en juego y por registrar) del más próximo al más lejano; el resto, del más reciente al más antiguo.
List<MatchLine> sortMatchLines(List<MatchLine> lines) {
  bool isUpcoming(MatchLine line) => line.progress == MatchProgress.toPlay || line.progress == MatchProgress.inProgress;
  final sorted = [...lines];
  sorted.sort((a, b) {
    final aUpcoming = isUpcoming(a);
    if (aUpcoming != isUpcoming(b)) return aUpcoming ? -1 : 1;
    final byDate = a.match.matchDate.compareTo(b.match.matchDate);
    return aUpcoming ? byDate : -byDate;
  });
  return sorted;
}
