import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/competition/data/models/standing_entry.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';

/// La estadística con la que se ordena a los jugadores.
enum LeaderMetric {
  goals(LocaleKeys.admin_competition_rankings_tab_goals),
  assists(LocaleKeys.admin_competition_rankings_tab_assists),
  cards(LocaleKeys.admin_competition_rankings_tab_cards);

  const LeaderMetric(this.label);

  final String label;

  int valueOf(PlayerStatsModel stats) => switch (this) {
        LeaderMetric.goals => stats.goals,
        LeaderMetric.assists => stats.assists,
        LeaderMetric.cards => stats.cards,
      };
}

/// Un jugador en una lista de líderes, con su posición (compartida si empata: 1, 2, 2, 4).
class RankedLeader {
  final int position;
  final PlayerStatsModel stats;
  final int value;

  const RankedLeader({required this.position, required this.stats, required this.value});
}

/// Cuántos líderes se enseñan por lista.
const int leadersShown = 10;

/// Los [limit] primeros jugadores por [metric], de más a menos, sin los que tienen cero. Quien empata comparte posición y la
/// siguiente se salta (1, 2, 2, 4); un empate se desempata por nombre solo para que el orden no cambie entre lecturas.
List<RankedLeader> rankLeaders(Iterable<PlayerStatsModel> players, LeaderMetric metric, {int limit = leadersShown}) {
  final withValue = [for (final player in players) if (metric.valueOf(player) > 0) player];
  withValue.sort((a, b) {
    final byValue = metric.valueOf(b).compareTo(metric.valueOf(a));
    return byValue != 0 ? byValue : (a.playerName ?? '').toLowerCase().compareTo((b.playerName ?? '').toLowerCase());
  });
  final ranked = <RankedLeader>[];
  for (var index = 0; index < withValue.length && index < limit; index++) {
    final value = metric.valueOf(withValue[index]);
    final tied = index > 0 && ranked[index - 1].value == value;
    ranked.add(RankedLeader(position: tied ? ranked[index - 1].position : index + 1, stats: withValue[index], value: value));
  }
  return ranked;
}

/// Una tabla de posiciones: la de un grupo («Grupo A») o la única de la liga (`groupNumber` null).
class StandingsGroup {
  final int? groupNumber;
  final List<StandingEntry> rows;

  const StandingsGroup({required this.groupNumber, required this.rows});
}

/// Reparte la tabla en una por grupo, por número de grupo; sin grupos es una sola. Dentro de cada una, por posición.
List<StandingsGroup> groupStandings(List<StandingEntry> standings) {
  final byGroup = <int?, List<StandingEntry>>{};
  for (final entry in standings) {
    byGroup.putIfAbsent(entry.groupNumber, () => []).add(entry);
  }
  final tables = [
    for (final group in byGroup.entries)
      StandingsGroup(groupNumber: group.key, rows: [...group.value]..sort((a, b) => a.position.compareTo(b.position))),
  ];
  tables.sort((a, b) => (a.groupNumber ?? 0).compareTo(b.groupNumber ?? 0));
  return tables;
}

/// La letra del grupo (1 → A); más allá de la Z, su número.
String groupLetter(int groupNumber) =>
    groupNumber >= 1 && groupNumber <= 26 ? String.fromCharCode('A'.codeUnitAt(0) + groupNumber - 1) : '$groupNumber';
