import 'package:sport_platform/modules/events/event_types/leagues/data/models/standing_model.dart';

/// Dónde está un equipo en la tabla de posiciones de un evento y cuánto le falta para el puesto de arriba.
class TeamStandingSummary {
  final int position;
  final int total;
  final int points;
  final int played;

  /// Los puntos que le faltan para alcanzar al equipo de arriba y el puesto de ese equipo; null si va primero.
  final int? pointsToPrevious;
  final int? previousPosition;

  const TeamStandingSummary({
    required this.position,
    required this.total,
    required this.points,
    required this.played,
    this.pointsToPrevious,
    this.previousPosition,
  });

  bool get isLeader => pointsToPrevious == null;
}

/// El resumen de [teamId] en [standings]; null si el equipo no está en la tabla (un evento de eliminación directa, o que aún
/// no empezó, no tiene tabla).
TeamStandingSummary? summarizeStanding(List<StandingModel> standings, String teamId) {
  final ordered = [...standings]..sort((a, b) => a.position.compareTo(b.position));
  final index = ordered.indexWhere((standing) => standing.teamId == teamId);
  if (index < 0) return null;
  final mine = ordered[index];
  final previous = index == 0 ? null : ordered[index - 1];
  return TeamStandingSummary(
    position: mine.position,
    total: ordered.length,
    points: mine.points,
    played: mine.played,
    pointsToPrevious: previous == null ? null : previous.points - mine.points,
    previousPosition: previous?.position,
  );
}
