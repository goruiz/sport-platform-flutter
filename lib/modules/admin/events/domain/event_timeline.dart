import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Un texto traducido con sus argumentos: la clave y lo que rellena sus `{}`.
class TimelineText {
  final String key;
  final Map<String, String> args;

  const TimelineText(this.key, [this.args = const {}]);
}

/// Dónde está un evento en el tiempo, como una frase: «Empieza mañana», «Termina dentro de 2 meses», «Terminó hace 16 meses».
class EventTimeline {
  /// La frase con un hueco `{when}`.
  final String sentenceKey;
  final TimelineText when;

  const EventTimeline(this.sentenceKey, this.when);
}

// Pasada esta distancia la frase cambia a meses y luego a años: «dentro de 3 meses» se lee mejor que «dentro de 90 días».
const int _maxDaysShownAsDays = 60;
const int _maxMonthsShownAsMonths = 18;
const int _daysPerMonth = 30;
const int _monthsPerYear = 12;

/// Los días enteros de [from] a [to] (solo cuenta la fecha); negativo si [to] es anterior.
int countDaysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Una distancia en días como la dice la gente. [signedDays] es negativo en el pasado.
TimelineText describeRelativeDays(int signedDays) {
  if (signedDays == 0) return const TimelineText(LocaleKeys.admin_events_timeline_when_today);
  final absoluteDays = signedDays.abs();
  if (absoluteDays <= _maxDaysShownAsDays) {
    if (absoluteDays == 1) {
      return TimelineText(signedDays > 0 ? LocaleKeys.admin_events_timeline_when_tomorrow : LocaleKeys.admin_events_timeline_when_yesterday);
    }
    return _counted(signedDays, future: LocaleKeys.admin_events_timeline_when_in_days, past: LocaleKeys.admin_events_timeline_when_days_ago, count: absoluteDays);
  }
  final months = (absoluteDays / _daysPerMonth).round();
  if (months <= _maxMonthsShownAsMonths) {
    return _counted(signedDays, future: LocaleKeys.admin_events_timeline_when_in_months, past: LocaleKeys.admin_events_timeline_when_months_ago, count: months);
  }
  return _counted(
    signedDays,
    future: LocaleKeys.admin_events_timeline_when_in_years,
    past: LocaleKeys.admin_events_timeline_when_years_ago,
    count: (months / _monthsPerYear).round(),
  );
}

TimelineText _counted(int signedDays, {required String future, required String past, required int count}) =>
    TimelineText(signedDays > 0 ? future : past, {'count': '$count'});

/// Dónde está el evento en el tiempo; null si las fechas no dicen nada útil (sin fechas, o ya empezó y no tiene fin).
EventTimeline? describeEventTimeline(DateTime? startDate, DateTime? endDate, DateTime today) {
  final daysUntilStart = startDate == null ? null : countDaysBetween(today, startDate);
  if (daysUntilStart != null && daysUntilStart > 0) {
    return EventTimeline(LocaleKeys.admin_events_timeline_starts, describeRelativeDays(daysUntilStart));
  }
  if (endDate == null) return null;
  final daysUntilEnd = countDaysBetween(today, endDate);
  final sentenceKey = daysUntilEnd >= 0 ? LocaleKeys.admin_events_timeline_ends : LocaleKeys.admin_events_timeline_ended;
  return EventTimeline(sentenceKey, describeRelativeDays(daysUntilEnd));
}
