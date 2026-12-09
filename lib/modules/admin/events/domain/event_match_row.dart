import 'package:sport_platform/modules/admin/events/data/models/event_holiday_model.dart';
import 'package:sport_platform/modules/admin/events/domain/event_match_group.dart';
import 'package:sport_platform/modules/admin/events/domain/holiday_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/match_group_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/match_row_action.dart';
import 'package:sport_platform/modules/admin/events/domain/match_status_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/match_timing_rules.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

const _venueSeparator = ' · ';

/// Lo que convierte un partido (que solo guarda ids) en algo legible.
class EventMatchRowContext {
  final Map<String, String> teamNamesById;
  final Map<String, String> courtLabelsById;
  final List<EventHolidayModel> holidays;

  /// El reloj, para saber qué partidos ya terminaron.
  final DateTime now;

  /// Lo que se escribe de un equipo que ya no está en la lista (se borró después de jugar).
  final String unknownTeamName;

  const EventMatchRowContext({
    required this.teamNamesById,
    required this.courtLabelsById,
    required this.holidays,
    required this.now,
    required this.unknownTeamName,
  });
}

/// Un partido de la lista con todo lo que su fila necesita ya decidido.
class EventMatchRow {
  final MatchModel match;
  final String homeTeamName;
  final String awayTeamName;
  final MatchStatus status;

  /// Qué falta hacer con él: registrar su resultado, esperarlo, nada (jugado) o nada todavía (en pausa).
  final EventMatchGroup group;

  /// Cancha y lugar juntos («Cancha 1 (Complejo Norte) · Estadio»); vacío si no tiene ninguno.
  final String venue;

  /// El feriado registrado en que cae un partido pendiente, que el calendario debió evitar; null si no cae en ninguno.
  final String? holidayName;

  /// Ya pasó su hora de saque: sus datos quedan fijos y solo cambia su estado.
  final bool hasStarted;

  /// Terminó: ya se puede registrar su resultado y ya no se suspende.
  final bool hasEnded;

  /// Su resultado puede registrarse ahora: terminó y se jugó (no está aplazado, suspendido ni cancelado).
  final bool canRecordResult;

  /// En orden de aparición.
  final List<MatchRowAction> actions;

  const EventMatchRow({
    required this.match,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.status,
    required this.group,
    required this.venue,
    required this.holidayName,
    required this.hasStarted,
    required this.hasEnded,
    required this.canRecordResult,
    required this.actions,
  });
}

EventMatchRow buildEventMatchRow(MatchModel match, EventMatchRowContext context) {
  final hasStarted = hasMatchStarted(match, context.now);
  final hasEnded = hasMatchEnded(match, context.now);
  final courtLabel = match.courtId == null ? null : context.courtLabelsById[match.courtId];
  return EventMatchRow(
    match: match,
    homeTeamName: context.teamNamesById[match.homeTeamId] ?? context.unknownTeamName,
    awayTeamName: context.teamNamesById[match.awayTeamId] ?? context.unknownTeamName,
    status: match.status,
    group: matchGroupOf(match, hasEnded: hasEnded),
    venue: [courtLabel, match.location].where((part) => part != null && part.isNotEmpty).join(_venueSeparator),
    holidayName: isPendingMatch(match) ? holidayOn(match.matchDate, context.holidays)?.name : null,
    hasStarted: hasStarted,
    hasEnded: hasEnded,
    // Un backend que no dice cuándo termina el partido no bloquea nada aquí: él decide.
    canRecordResult: canRecordResult(match, context.now) && canHaveResult(match.status),
    actions: availableMatchActions(match.status, hasEnded: hasEnded, hasStarted: hasStarted),
  );
}

/// Las filas en orden cronológico.
List<EventMatchRow> buildEventMatchRows(Iterable<MatchModel> matches, EventMatchRowContext context) {
  final sorted = [...matches]..sort((a, b) => a.matchDate.compareTo(b.matchDate));
  return [for (final match in sorted) buildEventMatchRow(match, context)];
}

/// Las filas cuyo equipo o lugar contiene [query] (sin importar mayúsculas ni tildes) y que son del [group] (todas si es `all`).
List<EventMatchRow> filterEventMatchRows(List<EventMatchRow> rows, {String query = '', EventMatchGroup group = EventMatchGroup.all}) {
  return rows.where((row) {
    final matchesQuery = matchesSearch(query, [row.homeTeamName, row.awayTeamName, row.venue]);
    return matchesQuery && (group == EventMatchGroup.all || row.group == group);
  }).toList();
}

/// Cuántos partidos tiene cada grupo (y `all`, el total) entre los que deja la búsqueda, para que cada ficha anuncie cuántos
/// muestra al tocarla.
Map<EventMatchGroup, int> countMatchesByGroup(List<EventMatchRow> rows) => {
      EventMatchGroup.all: rows.length,
      for (final group in EventMatchGroup.values.where((group) => group != EventMatchGroup.all))
        group: rows.where((row) => row.group == group).length,
    };

/// El grupo que se muestra. Uno que se quedó sin partidos (se registró el último resultado) vuelve a «Todos».
EventMatchGroup effectiveMatchGroup(EventMatchGroup selected, Map<EventMatchGroup, int> counts) =>
    (counts[selected] ?? 0) == 0 ? EventMatchGroup.all : selected;

/// «Cancha 1 (Complejo Norte)»: el nombre de una cancha solo es único dentro de su complejo, así que se nombra con él.
String formatCourtLabel(String courtName, String? complexName) =>
    complexName == null || complexName.isEmpty ? courtName : '$courtName ($complexName)';
