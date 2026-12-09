import 'package:sport_platform/core/network/json_reader.dart';

/// Lo que un jugador ha hecho en todos sus eventos (`GET /players/{id}/stats`).
class PlayerTotalsModel {
  final int matchesPlayed;
  final int goals;
  final int assists;
  final int yellowCards;
  final int redCards;
  final int fouls;

  const PlayerTotalsModel({
    required this.matchesPlayed,
    required this.goals,
    required this.assists,
    required this.yellowCards,
    required this.redCards,
    required this.fouls,
  });

  factory PlayerTotalsModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'estadísticas del jugador');
    return PlayerTotalsModel(
      matchesPlayed: reader.requiredInt('matchesPlayed'),
      goals: reader.requiredInt('goals'),
      assists: reader.requiredInt('assists'),
      yellowCards: reader.requiredInt('yellowCards'),
      redCards: reader.requiredInt('redCards'),
      fouls: reader.requiredInt('fouls'),
    );
  }
}

/// Las cifras de una cuenta que además es jugador, con el equipo en que el backend lo muestra.
class UserStatisticsModel {
  final String? teamName;
  final PlayerTotalsModel totals;

  const UserStatisticsModel({required this.teamName, required this.totals});
}
