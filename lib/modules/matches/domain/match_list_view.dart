import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_day_groups.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/modules/matches/domain/match_rules.dart';

/// Qué partidos muestra la lista de Partidos: los que vienen, los que ya tienen resultado o todos.
enum MatchListFilter { upcoming, results, all }

/// Lo que dibuja la lista de Partidos para un filtro: los partidos en vivo arriba, sin agrupar, y el resto agrupado por día.
class MatchListView {
  final List<MatchModel> live;
  final List<MatchDayGroup> groups;

  const MatchListView({required this.live, required this.groups});

  bool get isEmpty => live.isEmpty && groups.isEmpty;
}

/// Cuántos partidos da cada filtro, para el número de cada ficha.
Map<MatchListFilter, int> countMatchesByFilter(List<MatchModel> matches, DateTime now) => {
      for (final filter in MatchListFilter.values) filter: _selectMatches(matches, filter, now).length,
    };

/// La lista de [filter]: los partidos en vivo suben arriba y el resto se agrupa por día. «Próximos» y «Todos» van del más
/// cercano al más lejano; «Resultados», del más reciente al más antiguo. Un partido en vivo no aparece en «Resultados».
MatchListView buildMatchListView(List<MatchModel> matches, MatchListFilter filter, DateTime now) {
  final selected = _selectMatches(matches, filter, now);
  final live = [for (final match in selected) if (matchRowPhaseOf(match) == MatchRowPhase.live) match];
  final rest = [for (final match in selected) if (matchRowPhaseOf(match) != MatchRowPhase.live) match];
  return MatchListView(live: live, groups: groupMatchesByDay(rest));
}

List<MatchModel> _selectMatches(List<MatchModel> matches, MatchListFilter filter, DateTime now) {
  switch (filter) {
    case MatchListFilter.upcoming:
      final live = matches.where((match) => matchRowPhaseOf(match) == MatchRowPhase.live).toList();
      return [...live, ...upcomingMatches(matches, now).where((match) => !live.contains(match))];
    case MatchListFilter.results:
      return playedMatches(matches).where((match) => matchRowPhaseOf(match) == MatchRowPhase.finished).toList();
    case MatchListFilter.all:
      return matchesInCalendarOrder(matches);
  }
}
