import 'package:intl/intl.dart';
import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/holidays/data/models/holiday_model.dart';
import 'package:sport_platform/modules/admin/holidays/domain/holiday_scope.dart';
import 'package:sport_platform/modules/admin/holidays/domain/recurring_day.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';

/// Cuántos descansos caben en una página de la lista.
const int holidaysPageSize = 10;

/// Separa el primer y el último día de un rango en su rótulo.
const String _dateRangeSeparator = ' – ';

/// Un descanso tal como lo muestra la lista.
class HolidayRow {
  final HolidayModel holiday;

  /// Los días de la ocurrencia que sucede ahora o viene después (hoy incluido); null para uno de una sola vez que ya terminó.
  /// Un descanso que empezó y aún no termina cuenta como próximo.
  final DaySpan? nextOccurrence;

  /// Cuántos días dura (1 si es un solo día).
  final int dayCount;

  const HolidayRow({required this.holiday, required this.nextOccurrence, required this.dayCount});

  bool get isPast => nextOccurrence == null;

  /// Los días que se muestran: los de la próxima ocurrencia o, si ya terminó, los suyos.
  DaySpan get shownSpan => nextOccurrence ?? spanStartingInYear(holiday, holiday.date.year);
}

HolidayRow buildHolidayRow(HolidayModel holiday, DateTime today) => HolidayRow(
      holiday: holiday,
      nextOccurrence: findNextOccurrence(holiday, today),
      dayCount: daysAfterStart(holiday) + 1,
    );

/// Las filas que coinciden con [query] (en el nombre) y con [scope]. Siempre devuelve una lista nueva.
List<HolidayRow> filterHolidayRows(List<HolidayRow> rows, {String query = '', HolidayScope scope = HolidayScope.all}) =>
    rows.where((row) => matchesSearch(query, [row.holiday.name]) && _matchesScope(row, scope)).toList();

bool _matchesScope(HolidayRow row, HolidayScope scope) => switch (scope) {
      HolidayScope.all => true,
      HolidayScope.upcoming => !row.isPast,
      HolidayScope.past => row.isPast,
      HolidayScope.recurring => row.holiday.recurring,
    };

/// Cuántas filas da cada alcance, para el número de sus fichas.
Map<HolidayScope, int> countRowsByScope(List<HolidayRow> rows) => {
      for (final scope in HolidayScope.values) scope: rows.where((row) => _matchesScope(row, scope)).length,
    };

/// Lo que viene primero, lo más próximo antes; luego los de una sola vez que ya pasaron, el más reciente primero.
int compareHolidayRows(HolidayRow first, HolidayRow second) {
  final firstNext = first.nextOccurrence;
  final secondNext = second.nextOccurrence;
  if (firstNext != null && secondNext != null) {
    final byStart = firstNext.start.compareTo(secondNext.start);
    return byStart != 0 ? byStart : _compareNames(first, second);
  }
  if (firstNext != null || secondNext != null) return firstNext != null ? -1 : 1;
  final byDate = second.holiday.date.compareTo(first.holiday.date);
  return byDate != 0 ? byDate : _compareNames(first, second);
}

int _compareNames(HolidayRow first, HolidayRow second) =>
    foldForComparison(first.holiday.name).compareTo(foldForComparison(second.holiday.name));

/// Las filas ya filtradas y ordenadas.
List<HolidayRow> arrangeHolidayRows(List<HolidayRow> rows, {String query = '', HolidayScope scope = HolidayScope.all}) =>
    filterHolidayRows(rows, query: query, scope: scope)..sort(compareHolidayRows);

/// Los días escritos en el idioma de [languageCode], con el día de la semana: «vie, 25 dic 2026» o, si son varios,
/// «lun, 2 nov 2026 – mié, 4 nov 2026». Necesita los datos de fecha del idioma ya cargados (la app los carga al arrancar).
String formatHolidaySpan(DaySpan span, String languageCode) {
  final format = DateFormat.yMMMEd(languageCode);
  final start = format.format(span.start);
  return span.start == span.end ? start : '$start$_dateRangeSeparator${format.format(span.end)}';
}
