import 'package:sport_platform/core/network/json_reader.dart';

/// Lo que un equipo ha hecho en todos sus eventos: sus partidos jugados (los que tienen resultado) y las tarjetas y faltas
/// de la cronología de esos partidos.
class TeamStatsModel {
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

  const TeamStatsModel({
    required this.eventsEnrolled,
    required this.matchesPlayed,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.goalDifference,
    required this.yellowCards,
    required this.redCards,
    required this.fouls,
  });

  factory TeamStatsModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'estadísticas del equipo');
    return TeamStatsModel(
      eventsEnrolled: reader.requiredInt('eventsEnrolled'),
      matchesPlayed: reader.requiredInt('matchesPlayed'),
      wins: reader.requiredInt('wins'),
      draws: reader.requiredInt('draws'),
      losses: reader.requiredInt('losses'),
      goalsFor: reader.requiredInt('goalsFor'),
      goalsAgainst: reader.requiredInt('goalsAgainst'),
      goalDifference: reader.requiredInt('goalDifference'),
      yellowCards: reader.requiredInt('yellowCards'),
      redCards: reader.requiredInt('redCards'),
      fouls: reader.requiredInt('fouls'),
    );
  }
}

/// Un partido del historial de un equipo, contado desde su lado.
class TeamMatchHistoryModel {
  final String matchId;
  final DateTime matchDate;

  /// Null cuando el evento no es uno que quien mira pueda leer.
  final String? eventName;

  /// `HOME` o `AWAY`; uno que no conocemos se muestra tal cual.
  final String side;
  final String? opponentName;

  /// Null mientras el partido no tiene resultado.
  final int? goalsFor;
  final int? goalsAgainst;

  /// `WIN`, `DRAW` o `LOSS`; null mientras no hay resultado.
  final String? result;

  /// El estado del partido como está guardado (texto libre en el backend).
  final String status;

  const TeamMatchHistoryModel({
    required this.matchId,
    required this.matchDate,
    required this.eventName,
    required this.side,
    required this.opponentName,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.result,
    required this.status,
  });

  factory TeamMatchHistoryModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'partido del equipo');
    return TeamMatchHistoryModel(
      matchId: reader.requiredString('matchId'),
      matchDate: reader.requiredDateTime('matchDate'),
      eventName: reader.optionalString('eventName'),
      side: reader.requiredString('side'),
      opponentName: reader.optionalString('opponentName'),
      goalsFor: reader.optionalInt('goalsFor'),
      goalsAgainst: reader.optionalInt('goalsAgainst'),
      result: reader.optionalString('result'),
      status: reader.requiredString('status'),
    );
  }
}

/// Lo que un jugador hizo con el equipo, contado desde las cronologías de sus partidos.
class TeamPlayerStatsModel {
  final String playerId;

  /// Null si el jugador se borró después de jugar.
  final String? playerName;

  /// Falso para quien jugó con el equipo y salió de él: sus eventos lo mantienen en el ranking.
  final bool onRoster;
  final int matchesPlayed;
  final int goals;
  final int assists;
  final int yellowCards;
  final int redCards;
  final int fouls;

  const TeamPlayerStatsModel({
    required this.playerId,
    required this.playerName,
    required this.onRoster,
    required this.matchesPlayed,
    required this.goals,
    required this.assists,
    required this.yellowCards,
    required this.redCards,
    required this.fouls,
  });

  factory TeamPlayerStatsModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'estadísticas del jugador');
    return TeamPlayerStatsModel(
      playerId: reader.requiredString('playerId'),
      playerName: reader.optionalString('playerName'),
      onRoster: reader.flag('onRoster'),
      matchesPlayed: reader.requiredInt('matchesPlayed'),
      goals: reader.requiredInt('goals'),
      assists: reader.requiredInt('assists'),
      yellowCards: reader.requiredInt('yellowCards'),
      redCards: reader.requiredInt('redCards'),
      fouls: reader.requiredInt('fouls'),
    );
  }
}
