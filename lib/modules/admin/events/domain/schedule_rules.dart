import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/events/data/models/schedule_config_model.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_refusal.dart';
import 'package:sport_platform/modules/admin/events/domain/week_day.dart';
import 'package:sport_platform/modules/courts/data/models/court_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Con qué arranca el formulario cuando el evento aún no tiene calendario: partidos el fin de semana, de una hora cada uno.
abstract final class ScheduleDefaults {
  static const List<WeekDay> playDays = [WeekDay.saturday, WeekDay.sunday];
  static const String startTime = '09:00';
  static const int matchDurationMinutes = 60;
  static const int breakBetweenMatchesMinutes = 15;
}

/// Los mínimos del formulario (los mismos que valida el backend).
abstract final class ScheduleLimits {
  static const int minDurationMinutes = 1;
  static const int minBreakMinutes = 0;

  /// `HH:mm` es lo que muestra y entrega el selector de hora; la configuración guardada puede traer también los segundos.
  static const int timeTextLength = 5;
}

/// Los campos del formulario, con el nombre con que el backend los reporta en un 400 de validación.
enum ScheduleFormField {
  playDays('playDays'),
  startTime('startTime'),
  matchDurationMinutes('matchDurationMinutes'),
  breakBetweenMatchesMinutes('breakBetweenMatchesMinutes'),
  courtId('courtId');

  const ScheduleFormField(this.apiName);

  final String apiName;
}

/// Lo que el formulario muestra: los valores antes de volverse una petición.
class ScheduleFormValues {
  final List<WeekDay> playDays;
  final String startTime;
  final int matchDurationMinutes;
  final int breakBetweenMatchesMinutes;

  /// El id de la cancha; vacío es «sin cancha».
  final String courtId;

  const ScheduleFormValues({
    required this.playDays,
    required this.startTime,
    required this.matchDurationMinutes,
    required this.breakBetweenMatchesMinutes,
    this.courtId = '',
  });
}

/// Las canchas de los complejos del evento: entre cuántas reparte el backend los partidos y a qué complejos pertenecen.
class EventCourtsSummary {
  final int courtCount;

  /// Los complejos que tienen al menos una cancha, por nombre.
  final List<String> sportComplexNames;

  const EventCourtsSummary({required this.courtCount, required this.sportComplexNames});
}

/// Qué está mal en un número que se escribe (duración o descanso).
enum NumberProblem { empty, notWhole, belowMinimum }

/// Los días que la app conoce, en el orden de la semana; cualquier otro texto que haya guardado el backend se ignora.
List<WeekDay> parsePlayDays(List<String> rawDays) {
  final normalized = rawDays.map((day) => day.trim().toUpperCase()).toSet();
  return [for (final day in WeekDay.values) if (normalized.contains(day.apiValue)) day];
}

/// Lo que muestra el formulario: la configuración guardada del evento o, si no tiene, los valores por defecto.
ScheduleFormValues buildScheduleFormValues(ScheduleConfigModel? config) {
  if (config == null) {
    return const ScheduleFormValues(
      playDays: ScheduleDefaults.playDays,
      startTime: ScheduleDefaults.startTime,
      matchDurationMinutes: ScheduleDefaults.matchDurationMinutes,
      breakBetweenMatchesMinutes: ScheduleDefaults.breakBetweenMatchesMinutes,
    );
  }
  final startTime = config.startTime.length > ScheduleLimits.timeTextLength ? config.startTime.substring(0, ScheduleLimits.timeTextLength) : config.startTime;
  return ScheduleFormValues(
    playDays: parsePlayDays(config.playDays),
    startTime: startTime,
    matchDurationMinutes: config.matchDurationMinutes,
    breakBetweenMatchesMinutes: config.breakBetweenMatchesMinutes,
    courtId: config.courtId ?? '',
  );
}

/// La petición de guardar. El backend reemplaza la configuración entera, así que viajan también los días sin juego y el
/// descanso entre tiempos (que el generador aún no usa) tal como estaba.
Map<String, dynamic> buildSaveScheduleRequest(ScheduleFormValues values, List<String> blockedDates, ScheduleConfigModel? savedConfig) => {
      'playDays': [for (final day in values.playDays) day.apiValue],
      'startTime': values.startTime,
      'matchDurationMinutes': values.matchDurationMinutes,
      'breakBetweenHalvesMinutes': savedConfig?.breakBetweenHalvesMinutes ?? 0,
      'breakBetweenMatchesMinutes': values.breakBetweenMatchesMinutes,
      'courtId': values.courtId.isEmpty ? null : values.courtId,
      'blockedDates': ([...blockedDates]..sort()),
    };

/// Qué le pasa a un número escrito en el formulario; null si está bien.
NumberProblem? checkWholeNumber(String? text, {required int minimum}) {
  final trimmed = (text ?? '').trim();
  if (trimmed.isEmpty) return NumberProblem.empty;
  final value = int.tryParse(trimmed);
  if (value == null) return NumberProblem.notWhole;
  return value < minimum ? NumberProblem.belowMinimum : null;
}

/// Un partido que aún falta por jugar: en un estado pendiente y sin resultado. El generador reemplaza estos. **Debe coincidir
/// con `MatchStatus.isPending` del backend.**
bool isPendingMatch(MatchModel match) {
  const pendingStatuses = {MatchStatus.scheduled, MatchStatus.postponed, MatchStatus.suspended, MatchStatus.rescheduled};
  return pendingStatuses.contains(match.status) && match.homeScore == null && match.awayScore == null;
}

/// Cuántos partidos crearía generar el calendario: cada cruce entre los equipos inscritos que aún no se resolvió. Un cruce se
/// resuelve con cualquier partido que no esté pendiente (jugado, en juego o cancelado). Es la regla del backend.
int countMatchesToSchedule(List<String> registeredTeamIds, List<MatchModel> matches) {
  final teamCount = registeredTeamIds.length;
  final allPairings = teamCount * (teamCount - 1) ~/ 2;
  final registered = registeredTeamIds.toSet();
  final settledPairings = <String>{
    for (final match in matches)
      if (!isPendingMatch(match) &&
          match.homeTeamId != match.awayTeamId &&
          registered.contains(match.homeTeamId) &&
          registered.contains(match.awayTeamId))
        ([match.homeTeamId, match.awayTeamId]..sort()).join('|'),
  };
  final left = allPairings - settledPairings.length;
  return left < 0 ? 0 : left;
}

/// Entre cuántas canchas reparte el calendario los partidos: las de los complejos donde se juega el evento.
EventCourtsSummary summarizeEventCourts(List<String> sportComplexIds, List<CourtModel> courts) {
  final complexIds = sportComplexIds.toSet();
  final courtsOfTheEvent = courts.where((court) => court.sportComplexId != null && complexIds.contains(court.sportComplexId)).toList();
  final names = {
    for (final court in courtsOfTheEvent)
      if (court.sportComplexName != null && court.sportComplexName!.isNotEmpty) court.sportComplexName!,
  }.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return EventCourtsSummary(courtCount: courtsOfTheEvent.length, sportComplexNames: names);
}

/// Las frases en inglés con que el backend explica que el calendario no cabe (aún sin código): la app Flutter de jugadores y
/// el panel web las reconocen por las mismas palabras.
const List<String> _cannotFitMarkers = ['play days', 'date range'];

/// La clave del texto de un fallo del calendario que la app reconoce; null si es otro (se muestra el mensaje genérico).
String? scheduleFailureKey(String? backendMessage) {
  if (backendMessage == null) return null;
  if (backendMessage == ChampionshipRefusal.eventComplexesWithoutCourts.apiCode) return LocaleKeys.admin_schedule_errors_complexes_without_courts;
  return _cannotFitMarkers.any(backendMessage.contains) ? LocaleKeys.admin_schedule_errors_cannot_fit : null;
}

/// Una hora `HH:mm` como (hora, minuto); null si el texto no lo es.
({int hour, int minute})? parseTimeText(String text) {
  final parts = text.split(':');
  if (parts.length < 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return (hour: hour, minute: minute);
}

/// La hora en el formato `HH:mm` que entiende el backend.
String formatTimeText({required int hour, required int minute}) => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

/// El día con que abre el selector de fecha: hoy si cae dentro del evento; si no, el extremo más cercano.
DateTime pickInitialDay({required DateTime today, required DateTime first, required DateTime last}) {
  if (today.isBefore(first)) return first;
  if (today.isAfter(last)) return last;
  return today;
}
