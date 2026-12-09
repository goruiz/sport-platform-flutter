import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/admin/events/domain/event_list_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/event_status_rules.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Un partido del resumen que se comparte, ya con los nombres de sus equipos.
class EventSummaryMatch {
  final DateTime date;
  final String homeName;
  final String awayName;
  final int? homeScore;
  final int? awayScore;
  final MatchStatus status;

  const EventSummaryMatch({
    required this.date,
    required this.homeName,
    required this.awayName,
    required this.status,
    this.homeScore,
    this.awayScore,
  });
}

/// El separador de las columnas: el punto y coma lo abren bien las hojas de cálculo en español.
const String csvSeparator = ';';

/// El resumen de un evento como CSV: sus datos, los equipos inscritos y los partidos. [translate] resuelve las claves en el
/// idioma activo (la función no lee el idioma por su cuenta para poder probarla).
String buildEventSummaryCsv({
  required EventModel event,
  required List<String> teamNames,
  required List<EventSummaryMatch> matches,
  required String Function(String key) translate,
}) {
  final status = event.statusType;
  final rows = <List<String>>[
    [translate(LocaleKeys.admin_events_report_field), translate(LocaleKeys.admin_events_report_value)],
    [translate(LocaleKeys.admin_events_report_event), event.name],
    [translate(LocaleKeys.admin_events_report_description), event.description ?? ''],
    [translate(LocaleKeys.admin_events_report_status), status == null ? event.status : translate(eventStatusLabelKey(status))],
    [translate(LocaleKeys.admin_events_report_format), event.eventFormatName ?? ''],
    [translate(LocaleKeys.admin_events_report_start_date), DateFormatters.apiDate(event.startDate)],
    [translate(LocaleKeys.admin_events_report_end_date), DateFormatters.apiDate(event.endDate)],
    [translate(LocaleKeys.admin_events_report_players_per_team), formatPlayersRange(event.minPlayersPerTeam, event.maxPlayersPerTeam)],
    [translate(LocaleKeys.admin_events_report_registered_teams), '${teamNames.length}'],
    [translate(LocaleKeys.admin_events_report_matches), '${matches.length}'],
    const [],
    [translate(LocaleKeys.admin_events_report_teams_title)],
    for (final name in teamNames) [name],
    const [],
    [translate(LocaleKeys.admin_events_report_matches_title)],
    [
      translate(LocaleKeys.admin_events_report_col_date),
      translate(LocaleKeys.admin_events_report_col_home),
      translate(LocaleKeys.admin_events_report_col_score),
      translate(LocaleKeys.admin_events_report_col_away),
      translate(LocaleKeys.admin_events_report_col_status),
    ],
    for (final match in matches) _matchRow(match, translate),
  ];
  return rows.map(_toCsvLine).join('\n');
}

List<String> _matchRow(EventSummaryMatch match, String Function(String key) translate) {
  final hasScore = match.homeScore != null && match.awayScore != null;
  return [
    DateFormatters.dateTime(match.date),
    match.homeName,
    hasScore ? '${match.homeScore} - ${match.awayScore}' : '',
    match.awayName,
    translate(match.status.label),
  ];
}

String _toCsvLine(List<String> cells) => cells.map(escapeCsvCell).join(csvSeparator);

/// Una celda con separador, comillas o salto de línea va entre comillas (y las comillas de dentro se duplican).
String escapeCsvCell(String cell) {
  final needsQuotes = cell.contains(csvSeparator) || cell.contains('"') || cell.contains('\n') || cell.contains('\r');
  return needsQuotes ? '"${cell.replaceAll('"', '""')}"' : cell;
}
