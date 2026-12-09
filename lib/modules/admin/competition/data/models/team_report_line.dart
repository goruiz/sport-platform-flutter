import 'package:sport_platform/core/network/json_reader.dart';

/// Lo que hizo un equipo en todos los eventos (`GET /teams/stats`, una línea por equipo que quien mira puede ver). Las
/// cifras las suma el backend: cuenta los partidos con resultado y las tarjetas y faltas de su cronología.
class TeamReportLine {
  final String teamId;
  final String teamName;

  /// El administrador al que pertenece el equipo; null en los del propietario.
  final String? organizationId;
  final int eventsEnrolled;
  final int matchesPlayed;
  final int wins;
  final int draws;
  final int losses;
  final int goalsFor;
  final int goalsAgainst;
  final int goalDifference;
  final int yellowCards;
  final int redCards;
  final int fouls;

  const TeamReportLine({
    required this.teamId,
    required this.teamName,
    this.organizationId,
    this.eventsEnrolled = 0,
    this.matchesPlayed = 0,
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
    this.goalsFor = 0,
    this.goalsAgainst = 0,
    this.goalDifference = 0,
    this.yellowCards = 0,
    this.redCards = 0,
    this.fouls = 0,
  });

  factory TeamReportLine.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'reporte de equipo');
    // Una cifra que no llega es que no hubo nada que contar: cero.
    int count(String field) => reader.optionalInt(field) ?? 0;
    return TeamReportLine(
      teamId: reader.requiredString('teamId'),
      teamName: reader.textOrEmpty('teamName'),
      organizationId: reader.optionalString('organizationId'),
      eventsEnrolled: count('eventsEnrolled'),
      matchesPlayed: count('matchesPlayed'),
      wins: count('wins'),
      draws: count('draws'),
      losses: count('losses'),
      goalsFor: count('goalsFor'),
      goalsAgainst: count('goalsAgainst'),
      goalDifference: count('goalDifference'),
      yellowCards: count('yellowCards'),
      redCards: count('redCards'),
      fouls: count('fouls'),
    );
  }
}
