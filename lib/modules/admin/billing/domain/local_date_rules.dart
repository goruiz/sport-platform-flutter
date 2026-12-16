import 'package:sport_platform/core/utils/date_formatters.dart';

/// Días de calendario como texto `yyyy-MM-dd` (un `LocalDate` del backend). Se suman y se restan en UTC para que un cambio
/// de horario nunca mueva un día.

DateTime _utcDayOf(String date) {
  final parts = date.split('-').map(int.parse).toList();
  return DateTime.utc(parts[0], parts[1], parts[2]);
}

/// El día [date] como fecha local (medianoche), para mostrarlo y para el selector de fechas.
DateTime parseLocalDate(String date) {
  final day = _utcDayOf(date);
  return DateTime(day.year, day.month, day.day);
}

/// Hoy, como `yyyy-MM-dd`. [now] solo se pasa en los tests.
String todayAsLocalDate({DateTime? now}) => DateFormatters.apiDate(now ?? DateTime.now());

String addDaysToLocalDate(String date, int days) => DateFormatters.apiDate(_utcDayOf(date).add(Duration(days: days)));

/// Suma meses de calendario; si el día no existe en el mes de llegada cae en su último día (31 de enero + 1 mes = 28 de febrero).
String addMonthsToLocalDate(String date, int months) {
  final day = _utcDayOf(date);
  final totalMonths = day.year * 12 + (day.month - 1) + months;
  final year = totalMonths ~/ 12;
  final month = totalMonths % 12 + 1;
  final lastDayOfMonth = DateTime.utc(year, month + 1, 0).day;
  final dayOfMonth = day.day < lastDayOfMonth ? day.day : lastDayOfMonth;
  return DateFormatters.apiDate(DateTime.utc(year, month, dayOfMonth));
}

/// Cuántos días hay de [from] a [to]: positivo si [to] es posterior, 0 si es el mismo día, negativo si ya pasó.
int countDaysBetween(String from, String to) => _utcDayOf(to).difference(_utcDayOf(from)).inDays;
