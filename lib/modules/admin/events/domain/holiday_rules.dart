import 'package:sport_platform/modules/admin/events/data/models/event_holiday_model.dart';

/// Qué días cubre un feriado. Debe coincidir con `HolidaysEntity` del backend, que es quien omite los feriados al generar el
/// calendario: uno que se repite cada año cubre sus días en todos los años, y un 29 de febrero cae el 28 en los años sin 29.

const int _leapMonth = DateTime.february;
const int _leapDay = 29;
const int _lastFebruaryDayInACommonYear = 28;

/// El primer y el último día (incluidos) de una repetición.
typedef DaySpan = ({DateTime start, DateTime end});

bool _isLeapYear(int year) => (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

/// Los días son fechas sin hora; se arman en UTC para que sumar días no se desvíe por un cambio de horario.
DateTime _dayOf(int year, int month, int day) => DateTime.utc(year, month, day);

/// El día que cae en [year]: un 29 de febrero repetido cae el 28 en los años sin 29.
DateTime occurrenceInYear(DateTime date, int year) {
  final isMissingLeapDay = date.month == _leapMonth && date.day == _leapDay && !_isLeapYear(year);
  return _dayOf(year, date.month, isMissingLeapDay ? _lastFebruaryDayInACommonYear : date.day);
}

/// Los días que cubre cuando empieza en [year] (uno de una sola vez ignora el año). Una repetición conserva su duración, así
/// que una que empieza en diciembre puede terminar en enero.
DaySpan spanStartingInYear(EventHolidayModel holiday, int year) {
  final firstDay = _dayOf(holiday.date.year, holiday.date.month, holiday.date.day);
  final lastDay = _dayOf(holiday.endDate.year, holiday.endDate.month, holiday.endDate.day);
  final daysAfterStart = lastDay.difference(firstDay).inDays;
  final start = holiday.recurring ? occurrenceInYear(holiday.date, year) : firstDay;
  return (start: start, end: start.add(Duration(days: daysAfterStart)));
}

/// El día (sin hora) es uno de los que cubre el feriado.
bool holidayFallsOnDay(EventHolidayModel holiday, DateTime day) {
  final dayOnly = _dayOf(day.year, day.month, day.day);
  // Una repetición que empieza a fines de un año puede llegar al siguiente: también cuenta la del año anterior.
  final yearsItMayStartIn = holiday.recurring ? [day.year - 1, day.year] : [day.year];
  return yearsItMayStartIn.any((year) {
    final span = spanStartingInYear(holiday, year);
    return !dayOnly.isBefore(span.start) && !dayOnly.isAfter(span.end);
  });
}

/// El feriado que cae el día de un partido, si hay alguno.
EventHolidayModel? holidayOn(DateTime matchDate, List<EventHolidayModel> holidays) {
  for (final holiday in holidays) {
    if (holidayFallsOnDay(holiday, matchDate)) return holiday;
  }
  return null;
}
