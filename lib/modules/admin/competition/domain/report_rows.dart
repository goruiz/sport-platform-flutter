import 'package:sport_platform/modules/admin/competition/data/models/competition_data.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_event.dart';
import 'package:sport_platform/modules/admin/competition/domain/competition_activity.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';

/// Una línea del reporte de eventos: lo que se hizo en un evento.
class EventReportRow {
  final CompetitionEvent event;
  final EventActivity activity;

  const EventReportRow({required this.event, required this.activity});

  /// Goles por partido jugado; 0 si no se jugó ninguno.
  double get goalsPerMatch => activity.played == 0 ? 0 : activity.goals / activity.played;
}

/// Lo sumado de varias líneas.
class EventReportTotals {
  final int events;
  final int activeEvents;
  final int teams;
  final int matches;
  final int played;
  final int awaitingResult;
  final int goals;

  const EventReportTotals({
    this.events = 0,
    this.activeEvents = 0,
    this.teams = 0,
    this.matches = 0,
    this.played = 0,
    this.awaitingResult = 0,
    this.goals = 0,
  });

  /// Goles por partido jugado sobre **todos** los partidos con marcador, no un promedio de promedios.
  double get goalsPerMatch => played == 0 ? 0 : goals / played;
}

List<EventReportRow> buildEventReportRows(CompetitionData data, Map<String, EventActivity> activityByEventId) {
  final rows = [for (final event in data.events) EventReportRow(event: event, activity: activityByEventId[event.id] ?? EventActivity.none)];
  rows.sort((a, b) => compareEventsByRelevance(a.event, b.event));
  return rows;
}

EventReportTotals sumReportRows(Iterable<EventReportRow> rows) {
  var events = 0, active = 0, teams = 0, matches = 0, played = 0, awaiting = 0, goals = 0;
  for (final row in rows) {
    events++;
    if (row.event.status == EventStatus.active) active++;
    teams += row.activity.teams;
    matches += row.activity.matches;
    played += row.activity.played;
    awaiting += row.activity.awaitingResult;
    goals += row.activity.goals;
  }
  return EventReportTotals(
    events: events,
    activeEvents: active,
    teams: teams,
    matches: matches,
    played: played,
    awaitingResult: awaiting,
    goals: goals,
  );
}
