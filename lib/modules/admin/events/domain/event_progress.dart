import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_activity.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_registration.dart';
import 'package:sport_platform/modules/admin/events/domain/event_match_group.dart';
import 'package:sport_platform/modules/admin/events/domain/event_match_work.dart';
import 'package:sport_platform/modules/admin/events/domain/event_workspace_section.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Un partido lo juegan dos equipos: con menos inscritos no se puede programar ninguno.
const int minTeamsToScheduleMatch = 2;

/// Lo que un administrador debe hacer a continuación en un evento, en el orden en que va el trabajo.
enum EventNextStepKind {
  registerTeams(
    labelKey: LocaleKeys.admin_events_next_step_register_teams_label,
    reasonKey: LocaleKeys.admin_events_next_step_register_teams_reason,
    tone: StatusTone.info,
  ),
  generateCalendar(
    labelKey: LocaleKeys.admin_events_next_step_generate_calendar_label,
    reasonKey: LocaleKeys.admin_events_next_step_generate_calendar_reason,
    tone: StatusTone.info,
  ),

  /// Pide acción (ámbar): los resultados son lo que más urge.
  recordResults(
    labelKey: LocaleKeys.admin_events_next_step_record_results_label,
    reasonKey: LocaleKeys.admin_events_next_step_record_results_reason,
    tone: StatusTone.warn,
  ),

  /// Todo lo generado hasta ahora se jugó: un campeonato puede tener otra ronda o fase por generar.
  continueChampionship(
    labelKey: LocaleKeys.admin_events_next_step_continue_championship_label,
    reasonKey: LocaleKeys.admin_events_next_step_continue_championship_reason,
    tone: StatusTone.ok,
  );

  const EventNextStepKind({required this.labelKey, required this.reasonKey, required this.tone});

  /// El botón que lo hace («Inscribir equipos») y por qué es lo siguiente.
  final String labelKey;
  final String reasonKey;
  final StatusTone tone;
}

class EventNextStep {
  final EventNextStepKind kind;

  /// Dónde del espacio de trabajo se hace.
  final EventWorkspaceSection section;

  /// Los partidos con que abre la lista; null los muestra todos.
  final EventMatchGroup? matchGroup;

  const EventNextStep({required this.kind, required this.section, this.matchGroup});
}

/// Cuánto ha avanzado un evento, contado de sus equipos y sus partidos.
class EventProgress {
  final int teamCount;

  /// Los partidos que se van a jugar (o se jugaron): los cancelados no cuentan.
  final int matchCount;
  final int playedCount;

  /// Los que ya terminaron y no tienen resultado.
  final int awaitingResultCount;

  /// Cuándo empieza el próximo partido que aún no empezó; null si no hay.
  final DateTime? nextMatchAt;

  /// Null cuando no hay nada que hacer ahora (el evento terminó, se canceló o solo espera que se jueguen sus partidos).
  final EventNextStep? nextStep;

  const EventProgress({
    required this.teamCount,
    required this.matchCount,
    required this.playedCount,
    required this.awaitingResultCount,
    this.nextMatchAt,
    this.nextStep,
  });

  /// De 0 a 1: cuántos de los partidos ya tienen su resultado.
  double get playedFraction => matchCount == 0 ? 0 : playedCount / matchCount;
}

/// Los equipos y los partidos agrupados por el evento al que pertenecen; un partido sin evento se deja fuera.
EventActivity buildEventActivity(List<EventRegistration> registrations, List<MatchModel> matches) {
  final registrationsByEventId = <String, List<EventRegistration>>{};
  for (final registration in registrations) {
    registrationsByEventId.putIfAbsent(registration.eventId, () => []).add(registration);
  }
  final matchesByEventId = <String, List<MatchModel>>{};
  for (final match in matches) {
    final eventId = match.eventId;
    if (eventId != null) matchesByEventId.putIfAbsent(eventId, () => []).add(match);
  }
  return EventActivity(registrationsByEventId: registrationsByEventId, matchesByEventId: matchesByEventId);
}

/// Cuánto ha avanzado [event]. [now] se pasa de fuera para que todas las tarjetas de la pantalla se cuenten desde el mismo
/// instante.
EventProgress buildEventProgress(EventModel event, List<EventRegistration> registrations, List<MatchModel> matches, DateTime now) {
  // Un partido cancelado ni se jugó ni espera nada.
  final countedMatches = matches.where((match) => match.status != MatchStatus.cancelled).toList();
  final groups = [for (final match in countedMatches) eventMatchGroupOf(match, now)];
  final playedCount = groups.where((group) => group == EventMatchGroup.played).length;
  final awaitingResultCount = groups.where((group) => group == EventMatchGroup.toRecord).length;
  final teamCount = registrations.length;
  return EventProgress(
    teamCount: teamCount,
    matchCount: countedMatches.length,
    playedCount: playedCount,
    awaitingResultCount: awaitingResultCount,
    nextMatchAt: _findNextMatchAt(countedMatches, now),
    nextStep: getEventNextStep(
      event,
      teamCount: teamCount,
      matchCount: countedMatches.length,
      playedCount: playedCount,
      awaitingResultCount: awaitingResultCount,
    ),
  );
}

/// Qué hacer a continuación en el evento, o null si no hay nada ahora. El trabajo va: equipos, luego el calendario y luego el
/// resultado de cada partido.
EventNextStep? getEventNextStep(
  EventModel event, {
  required int teamCount,
  required int matchCount,
  required int playedCount,
  required int awaitingResultCount,
}) {
  final status = event.statusType;
  if (status == EventStatus.cancelled || status == EventStatus.finished) return null;

  if (teamCount < minTeamsToScheduleMatch) {
    return const EventNextStep(kind: EventNextStepKind.registerTeams, section: EventWorkspaceSection.teams);
  }
  if (matchCount == 0) {
    // Un formato con reglas tiene un campeonato que genera los partidos; uno sin ellas, el calendario de la lista.
    return EventNextStep(
      kind: EventNextStepKind.generateCalendar,
      section: event.hasChampionship ? EventWorkspaceSection.championship : EventWorkspaceSection.matches,
    );
  }
  if (awaitingResultCount > 0) {
    return const EventNextStep(kind: EventNextStepKind.recordResults, section: EventWorkspaceSection.matches, matchGroup: EventMatchGroup.toRecord);
  }
  if (event.hasChampionship && playedCount == matchCount) {
    return const EventNextStep(kind: EventNextStepKind.continueChampionship, section: EventWorkspaceSection.championship);
  }
  return null;
}

/// El próximo partido que aún no empezó y todavía se puede jugar.
DateTime? _findNextMatchAt(List<MatchModel> matches, DateTime now) {
  final upcoming = [
    for (final match in matches)
      if (eventMatchGroupOf(match, now) == EventMatchGroup.toPlay && !hasMatchStarted(match, now)) match.matchDate,
  ]..sort();
  return upcoming.firstOrNull;
}
