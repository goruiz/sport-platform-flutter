import 'package:sport_platform/core/network/json_reader.dart';

/// Una línea de la tabla de posiciones de un evento (`GET /events/{id}/standings`). En una fase de grupos trae el grupo al
/// que pertenece; en cualquier otra tabla, no.
class StandingEntry {
  final int position;
  final String teamId;
  final String teamName;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalsFor;
  final int goalsAgainst;
  final int goalDifference;
  final int points;

  /// Null si la tabla no es de grupos.
  final int? groupNumber;

  const StandingEntry({
    required this.position,
    required this.teamId,
    required this.teamName,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.goalDifference,
    required this.points,
    this.groupNumber,
  });

  factory StandingEntry.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'posición');
    return StandingEntry(
      position: reader.requiredInt('position'),
      teamId: reader.requiredString('teamId'),
      teamName: reader.textOrEmpty('teamName'),
      played: reader.requiredInt('played'),
      won: reader.requiredInt('won'),
      drawn: reader.requiredInt('drawn'),
      lost: reader.requiredInt('lost'),
      goalsFor: reader.requiredInt('goalsFor'),
      goalsAgainst: reader.requiredInt('goalsAgainst'),
      goalDifference: reader.requiredInt('goalDifference'),
      points: reader.requiredInt('points'),
      groupNumber: reader.optionalInt('groupNumber'),
    );
  }
}
