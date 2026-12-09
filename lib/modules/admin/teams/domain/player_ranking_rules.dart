import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_stats_model.dart';

/// Cuántos jugadores se pueden comparar lado a lado.
const int maxComparedPlayers = 3;

/// Cuál es la mejor cifra de una métrica en una comparación: la más alta o la más baja (menos tarjetas es mejor).
enum MetricBetterWhen { higher, lower }

/// Por qué se ordenan y se comparan los jugadores de un equipo, en el orden en que se ofrecen.
enum TeamPlayerMetric {
  goals(LocaleKeys.admin_teams_stats_metrics_goals, MetricBetterWhen.higher),
  assists(LocaleKeys.admin_teams_stats_metrics_assists, MetricBetterWhen.higher),
  matchesPlayed(LocaleKeys.admin_teams_stats_metrics_matches_played, MetricBetterWhen.higher),
  yellowCards(LocaleKeys.admin_teams_stats_metrics_yellow_cards, MetricBetterWhen.lower),
  redCards(LocaleKeys.admin_teams_stats_metrics_red_cards, MetricBetterWhen.lower),
  fouls(LocaleKeys.admin_teams_stats_metrics_fouls, MetricBetterWhen.lower);

  const TeamPlayerMetric(this.labelKey, this.betterWhen);

  final String labelKey;
  final MetricBetterWhen betterWhen;

  int valueOf(TeamPlayerStatsModel player) => switch (this) {
        goals => player.goals,
        assists => player.assists,
        matchesPlayed => player.matchesPlayed,
        yellowCards => player.yellowCards,
        redCards => player.redCards,
        fouls => player.fouls,
      };
}

class RankedTeamPlayer {
  final TeamPlayerStatsModel player;
  final int value;

  /// 1 es el mejor; quienes empatan comparten puesto y el siguiente salta (1, 1, 3).
  final int position;

  /// La cifra del jugador como parte de la más alta, de 0 a 1: el largo de su barra.
  final double barFraction;

  const RankedTeamPlayer({required this.player, required this.value, required this.position, required this.barFraction});
}

/// Los jugadores por la métrica (más primero; entre iguales, por nombre y el que no tiene nombre al final), con puestos y
/// barras. Siempre devuelve una lista nueva.
List<RankedTeamPlayer> rankTeamPlayers(List<TeamPlayerStatsModel> players, TeamPlayerMetric metric) {
  final sorted = [...players]..sort((first, second) {
      final byValue = metric.valueOf(second).compareTo(metric.valueOf(first));
      return byValue != 0 ? byValue : _compareNames(first.playerName, second.playerName);
    });
  final highest = sorted.isEmpty ? 0 : metric.valueOf(sorted.first);
  final ranked = <RankedTeamPlayer>[];
  int? previousValue;
  var previousPosition = 0;
  for (var index = 0; index < sorted.length; index++) {
    final value = metric.valueOf(sorted[index]);
    final position = value == previousValue ? previousPosition : index + 1;
    previousValue = value;
    previousPosition = position;
    ranked.add(RankedTeamPlayer(player: sorted[index], value: value, position: position, barFraction: highest > 0 ? value / highest : 0));
  }
  return ranked;
}

int _compareNames(String? first, String? second) {
  if (first == second) return 0;
  if (first == null) return 1;
  if (second == null) return -1;
  return foldForComparison(first).compareTo(foldForComparison(second));
}

/// Marca o desmarca a un jugador para la comparación; uno nuevo se ignora si la comparación ya está llena.
List<String> toggleComparedPlayer(List<String> selectedIds, String playerId, {int maxPlayers = maxComparedPlayers}) {
  if (selectedIds.contains(playerId)) return selectedIds.where((id) => id != playerId).toList();
  return selectedIds.length < maxPlayers ? [...selectedIds, playerId] : selectedIds;
}

bool canAddComparedPlayer(List<String> selectedIds, {int maxPlayers = maxComparedPlayers}) => selectedIds.length < maxPlayers;

/// Los marcados que siguen en la lista (uno que salió del ranking sale de la comparación).
List<String> keepExistingComparedPlayers(List<String> selectedIds, List<TeamPlayerStatsModel> players) {
  final existing = {for (final player in players) player.playerId};
  return selectedIds.where(existing.contains).toList();
}

class ComparisonCell {
  final String playerId;
  final int value;

  /// La mejor cifra de la fila, cuando los jugadores no tienen todos la misma.
  final bool isBest;

  const ComparisonCell({required this.playerId, required this.value, required this.isBest});
}

class ComparisonRow {
  final TeamPlayerMetric metric;
  final List<ComparisonCell> cells;

  const ComparisonRow({required this.metric, required this.cells});
}

/// Una fila por métrica con la cifra de cada jugador comparado y la mejor de cada fila marcada.
List<ComparisonRow> buildComparison(List<TeamPlayerStatsModel> players) => [
      for (final metric in TeamPlayerMetric.values) _buildRow(players, metric),
    ];

ComparisonRow _buildRow(List<TeamPlayerStatsModel> players, TeamPlayerMetric metric) {
  final values = [for (final player in players) metric.valueOf(player)];
  final best = values.isEmpty ? 0 : (metric.betterWhen == MetricBetterWhen.higher ? values.reduce((a, b) => a > b ? a : b) : values.reduce((a, b) => a < b ? a : b));
  final allEqual = values.every((value) => value == values.first);
  return ComparisonRow(
    metric: metric,
    cells: [
      for (var index = 0; index < players.length; index++)
        ComparisonCell(
          playerId: players[index].playerId,
          value: values[index],
          isBest: players.length > 1 && !allEqual && values[index] == best,
        ),
    ],
  );
}
