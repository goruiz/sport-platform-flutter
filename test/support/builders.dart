import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';

/// Un partido listo para usar en los tests: solo se dice lo que importa para la prueba.
MatchModel matchOf({
  String id = 'match-1',
  String homeTeamId = 'home',
  String awayTeamId = 'away',
  required DateTime date,
  MatchStatus status = MatchStatus.scheduled,
  int? homeScore,
  int? awayScore,
  int? homePenaltyScore,
  int? awayPenaltyScore,
  String? eventId = 'event-1',
  String? homeTeamName,
  String? awayTeamName,
  String? eventName,
}) {
  return MatchModel(
    id: id,
    homeTeamId: homeTeamId,
    awayTeamId: awayTeamId,
    matchDate: date,
    status: status,
    homeScore: homeScore,
    awayScore: awayScore,
    homePenaltyScore: homePenaltyScore,
    awayPenaltyScore: awayPenaltyScore,
    eventId: eventId,
    createdAt: DateTime(2026, 1, 1),
    homeTeamName: homeTeamName,
    awayTeamName: awayTeamName,
    eventName: eventName,
  );
}

EventModel eventOf({
  String id = 'event-1',
  String name = 'Liga',
  String status = 'ACTIVE',
  required DateTime startDate,
  required DateTime endDate,
  List<String> sportComplexIds = const [],
}) {
  return EventModel(
    id: id,
    name: name,
    format: '',
    status: status,
    startDate: startDate,
    endDate: endDate,
    createdAt: DateTime(2026, 1, 1),
    sportComplexIds: sportComplexIds,
  );
}
