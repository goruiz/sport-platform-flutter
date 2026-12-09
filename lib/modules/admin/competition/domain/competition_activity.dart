import 'package:sport_platform/modules/admin/competition/data/models/competition_event.dart';
import 'package:sport_platform/modules/admin/competition/data/models/team_registration.dart';
import 'package:sport_platform/modules/admin/competition/domain/match_progress.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';

/// Lo que ha pasado en un evento, contado en el teléfono porque el backend no tiene un resumen.
class EventActivity {
  final int teams;

  /// Los partidos del evento sin contar los cancelados.
  final int matches;
  final int played;
  final int awaitingResult;
  final int goals;

  const EventActivity({this.teams = 0, this.matches = 0, this.played = 0, this.awaitingResult = 0, this.goals = 0});

  static const EventActivity none = EventActivity();

  /// La parte de los partidos programados que ya se jugó (0 a 1); 0 sin partidos.
  double get progress => matches == 0 ? 0 : played / matches;
}

/// La actividad de cada evento, por su id. Mismas reglas de partido que el resumen del inicio.
Map<String, EventActivity> buildActivityByEventId({
  required Iterable<CompetitionEvent> events,
  required Iterable<TeamRegistration> registrations,
  required Iterable<MatchModel> matches,
  required DateTime now,
}) {
  final teamsByEvent = <String, int>{};
  for (final registration in registrations) {
    teamsByEvent.update(registration.eventId, (count) => count + 1, ifAbsent: () => 1);
  }
  final matchesByEvent = <String, List<MatchModel>>{};
  for (final match in matches) {
    final eventId = match.eventId;
    if (eventId != null) matchesByEvent.putIfAbsent(eventId, () => []).add(match);
  }
  return {
    for (final event in events) event.id: _activityOf(teamsByEvent[event.id] ?? 0, matchesByEvent[event.id] ?? const [], now),
  };
}

EventActivity _activityOf(int teams, List<MatchModel> matches, DateTime now) {
  var scheduled = 0;
  var played = 0;
  var awaiting = 0;
  var goals = 0;
  for (final match in matches) {
    final progress = classifyMatch(match, now);
    if (progress == MatchProgress.cancelled) continue;
    scheduled++;
    if (progress == MatchProgress.played) {
      played++;
      goals += (match.homeScore ?? 0) + (match.awayScore ?? 0);
    }
    if (progress == MatchProgress.awaitingResult) awaiting++;
  }
  return EventActivity(teams: teams, matches: scheduled, played: played, awaitingResult: awaiting, goals: goals);
}

/// Los eventos de lo que más importa a lo que menos: en curso, por iniciar (el que empieza antes primero) y, al final,
/// finalizados y cancelados (el más reciente primero).
int compareEventsByRelevance(CompetitionEvent a, CompetitionEvent b) {
  final byGroup = _relevanceGroup(a).compareTo(_relevanceGroup(b));
  if (byGroup != 0) return byGroup;
  final aDate = a.startDate;
  final bDate = b.startDate;
  if (aDate == null || bDate == null) return aDate == null ? (bDate == null ? 0 : 1) : -1;
  return _relevanceGroup(a) == 1 ? aDate.compareTo(bDate) : bDate.compareTo(aDate);
}

int _relevanceGroup(CompetitionEvent event) => switch (event.status) {
      EventStatus.active => 0,
      EventStatus.upcoming => 1,
      EventStatus.finished => 2,
      EventStatus.cancelled => 3,
      null => 4,
    };

