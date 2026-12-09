// Las fechas se manejan en UTC para que sumar o restar días siempre represente un día exacto.

/// Un día, o una serie de días seguidos, que puede repetirse cada año.
class RecurringDay {
  /// El primer día. Si se repite, solo importan el mes y el día.
  final DateTime date;

  /// El último día (incluido). Ausente o igual a [date] cuando dura un solo día.
  final DateTime? endDate;
  final bool recurring;

  const RecurringDay({
    required this.date,
    this.endDate,
    required this.recurring,
  });
}

/// El primer y el último día (ambos incluidos) de una ocurrencia.
class DaySpan {
  final DateTime start;
  final DateTime end;

  const DaySpan(this.start, this.end);

  @override
  bool operator ==(Object other) =>
      other is DaySpan && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'DaySpan($start, $end)';
}

const int _leapDayMonth = DateTime.february;
const int _leapDay = 29;
const int _lastDayOfFebruaryInACommonYear = 28;

/// Lee un día del backend (`yyyy-MM-dd`). Lanza [FormatException] si no lo es.
DateTime parseApiDay(String isoDate) {
  final parts = isoDate.split('-');
  if (parts.length != 3) {
    throw FormatException('No es una fecha yyyy-MM-dd: $isoDate');
  }
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// Un día cualquiera pasado a fecha sin hora en UTC.
DateTime toUtcDay(DateTime moment) =>
    DateTime.utc(moment.year, moment.month, moment.day);

bool _isLeapYear(int year) =>
    (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

/// El día en que cae en el año dado. Un 29 de febrero que se repite cae el 28 en los años que no tienen 29.
DateTime occurrenceInYear(DateTime day, int year) {
  final isLeapDay = day.month == _leapDayMonth && day.day == _leapDay;
  final occurrenceDay = isLeapDay && !_isLeapYear(year)
      ? _lastDayOfFebruaryInACommonYear
      : day.day;
  return DateTime.utc(year, day.month, occurrenceDay);
}

/// Los días que dura después del primero: 0 si es uno solo.
int daysAfterStart(RecurringDay recurringDay) {
  final end = recurringDay.endDate;
  return end == null ? 0 : end.difference(recurringDay.date).inDays;
}

/// Los días que cubre si empieza en el año dado (uno de una sola vez ignora el año). Una serie que se repite conserva su
/// duración, así que una que empieza en diciembre puede acabar en enero.
DaySpan spanStartingInYear(RecurringDay recurringDay, int year) {
  final start = recurringDay.recurring
      ? occurrenceInYear(recurringDay.date, year)
      : recurringDay.date;
  return DaySpan(
    start,
    start.add(Duration(days: daysAfterStart(recurringDay))),
  );
}

/// Si [day] es uno de los días en que cae.
bool fallsOnDay(RecurringDay recurringDay, DateTime day) {
  // Una serie que empieza tarde en un año puede llegar al siguiente: cuenta también la ocurrencia del año anterior.
  final yearsItMayStartIn = recurringDay.recurring
      ? [day.year - 1, day.year]
      : [day.year];
  return yearsItMayStartIn.any((startYear) {
    final span = spanStartingInYear(recurringDay, startYear);
    return !day.isBefore(span.start) && !day.isAfter(span.end);
  });
}

/// La ocurrencia que sucede en [today] o viene después: la primera que aún no terminó. Null para uno de una sola vez que ya pasó.
DaySpan? findNextOccurrence(RecurringDay recurringDay, DateTime today) {
  // Un descanso que empezó el diciembre pasado puede seguir en enero, así que cuenta también el año anterior.
  final yearsToLookIn = recurringDay.recurring
      ? [today.year - 1, today.year, today.year + 1]
      : [today.year];
  for (final year in yearsToLookIn) {
    final span = spanStartingInYear(recurringDay, year);
    if (!span.end.isBefore(today)) return span;
  }
  return null;
}
