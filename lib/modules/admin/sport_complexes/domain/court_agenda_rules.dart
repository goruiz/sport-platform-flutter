import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/court_availability_models.dart';

const int _minutesPerHour = 60;

/// Si un tramo del día de una cancha está libre o lo ocupa un partido.
enum AgendaEntryKind { free, busy }

/// Una línea del día de una cancha: un tramo libre o el partido que lo ocupa.
class AgendaTimelineEntry {
  final AgendaEntryKind kind;
  final DateTime startsAt;
  final DateTime endsAt;

  /// El partido que ocupa el tramo; null en uno libre.
  final AgendaBusySlot? busySlot;

  const AgendaTimelineEntry({required this.kind, required this.startsAt, required this.endsAt, this.busySlot});

  int get durationMinutes => minutesBetween(startsAt, endsAt);
}

/// Las cifras de arriba de la línea del día: cuántos tramos libres hay, cuánto suman y cuántos partidos ocupan la cancha.
class AgendaDaySummary {
  final int freeSlotCount;
  final int freeMinutes;
  final int matchCount;

  const AgendaDaySummary({required this.freeSlotCount, required this.freeMinutes, required this.matchCount});
}

/// Un texto traducido con lo que rellena sus `{}`.
class AgendaText {
  final String key;
  final Map<String, String> args;

  const AgendaText(this.key, [this.args = const {}]);
}

/// Los minutos enteros entre dos momentos (nunca negativos).
int minutesBetween(DateTime startsAt, DateTime endsAt) => endsAt.isAfter(startsAt) ? (endsAt.difference(startsAt).inSeconds / 60).round() : 0;

/// El día de la cancha de la primera hora a la última: los tramos libres y los partidos que ocupan el resto, en orden de
/// hora. Dos que empiezan juntos dejan primero al más corto.
List<AgendaTimelineEntry> buildDayTimeline(CourtDayAvailability availability) {
  final entries = [
    for (final slot in availability.freeSlots) AgendaTimelineEntry(kind: AgendaEntryKind.free, startsAt: slot.startsAt, endsAt: slot.endsAt),
    for (final slot in availability.busySlots)
      AgendaTimelineEntry(kind: AgendaEntryKind.busy, startsAt: slot.startsAt, endsAt: slot.endsAt, busySlot: slot),
  ];
  entries.sort((first, second) {
    final byStart = first.startsAt.compareTo(second.startsAt);
    return byStart != 0 ? byStart : first.durationMinutes.compareTo(second.durationMinutes);
  });
  return entries;
}

AgendaDaySummary summarizeDay(CourtDayAvailability availability) => AgendaDaySummary(
      freeSlotCount: availability.freeSlots.length,
      freeMinutes: availability.freeSlots.fold(0, (total, slot) => total + minutesBetween(slot.startsAt, slot.endsAt)),
      matchCount: availability.busySlots.length,
    );

/// Cuánto dura un tramo como texto a traducir: «2 h 30 min», «2 h» o «45 min». Las unidades salen del diccionario y cada
/// idioma escribe las suyas.
AgendaText describeDuration(int totalMinutes) {
  final hours = totalMinutes ~/ _minutesPerHour;
  final minutes = totalMinutes % _minutesPerHour;
  if (hours == 0) return AgendaText(LocaleKeys.admin_sport_complexes_agenda_duration_minutes, {'minutes': '$minutes'});
  if (minutes == 0) return AgendaText(LocaleKeys.admin_sport_complexes_agenda_duration_hours, {'hours': '$hours'});
  return AgendaText(LocaleKeys.admin_sport_complexes_agenda_duration_hours_minutes, {'hours': '$hours', 'minutes': '$minutes'});
}

/// «Local – Visitante»; null si no se conoce ninguno de los dos, para que la pantalla lo diga en su idioma.
String? describeTeams(String? homeTeamName, String? awayTeamName) =>
    homeTeamName == null && awayTeamName == null ? null : '${homeTeamName ?? '—'} – ${awayTeamName ?? '—'}';

/// El marcador de un partido que ya lo tiene («2 – 1»); null mientras falte alguno de los dos.
String? describeScore(int? homeScore, int? awayScore) => homeScore != null && awayScore != null ? '$homeScore – $awayScore' : null;

/// «18:00 – 19:30».
String describeTimeRange(DateTime startsAt, DateTime endsAt) => '${formatHourAndMinute(startsAt)} – ${formatHourAndMinute(endsAt)}';

String formatHourAndMinute(DateTime moment) => '${moment.hour.toString().padLeft(2, '0')}:${moment.minute.toString().padLeft(2, '0')}';

/// El día a medianoche, sin la hora.
DateTime dateOnly(DateTime moment) => DateTime(moment.year, moment.month, moment.day);

/// El día [days] después (o antes, si es negativo) a medianoche; suma días de calendario, no de 24 horas, así el cambio de
/// horario no corre el día.
DateTime addDaysToDate(DateTime day, int days) => DateTime(day.year, day.month, day.day + days);

/// Los partidos de una cancha por inicio, el más próximo primero; una copia, la lista original no cambia.
List<T> sortByStart<T>(List<T> matches, DateTime Function(T match) startOf) => [...matches]..sort((a, b) => startOf(a).compareTo(startOf(b)));

/// Cuántos años antes y después de hoy deja elegir el selector de fecha de la agenda.
class AgendaLimits {
  AgendaLimits._();

  static const int datePickerYearsBefore = 1;
  static const int datePickerYearsAfter = 2;
}
