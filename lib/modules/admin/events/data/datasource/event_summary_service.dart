import 'package:sport_platform/modules/admin/events/data/datasource/event_registrations_service.dart';
import 'package:sport_platform/modules/admin/events/domain/event_summary.dart';
import 'package:sport_platform/modules/admin/events/domain/event_team_rules.dart';
import 'package:sport_platform/modules/matches/data/datasource/matches_service.dart';

/// Lo que el resumen compartible de un evento necesita leer: los equipos inscritos y sus partidos, con los nombres de los
/// equipos ya puestos.
class EventSummaryData {
  final List<String> teamNames;
  final List<EventSummaryMatch> matches;

  const EventSummaryData({required this.teamNames, required this.matches});
}

class EventSummaryService {
  final EventRegistrationsService _registrations;
  final MatchesService _matches;

  EventSummaryService({EventRegistrationsService? registrations, MatchesService? matches})
      : _registrations = registrations ?? EventRegistrationsService(),
        _matches = matches ?? MatchesService();

  Future<EventSummaryData> load(String eventId) async {
    final (registrations, matches) = await (_registrations.getByEvent(eventId), _matches.getByEvent(eventId)).wait;
    final namesById = {for (final registration in registrations) registration.teamId: registration.teamName};
    return EventSummaryData(
      teamNames: [for (final registration in sortRegistrationsByTeamName(registrations)) registration.teamName],
      matches: [
        for (final match in matches)
          EventSummaryMatch(
            date: match.matchDate,
            homeName: match.homeTeamName ?? namesById[match.homeTeamId] ?? '',
            awayName: match.awayTeamName ?? namesById[match.awayTeamId] ?? '',
            homeScore: match.homeScore,
            awayScore: match.awayScore,
            status: match.status,
          ),
      ],
    );
  }
}
