import 'package:sport_platform/core/utils/date_formatters.dart';

/// Los límites de lo que se escribe, repetidos del backend (`@Size`): si uno cambia, cambia el otro.
class HolidayLimits {
  HolidayLimits._();

  static const int nameMaxLength = 100;
}

/// Lo que el formulario envía. **Siempre van los cuatro campos**: el update del backend ignora los `null`, así que un rango
/// vuelve a ser un solo día enviando un fin igual al inicio. Sin fin elegido, el fin es el inicio.
Map<String, dynamic> buildHolidayRequest({
  required String name,
  required DateTime date,
  required DateTime? endDate,
  required bool recurring,
}) =>
    {
      'name': name.trim(),
      'date': DateFormatters.apiDate(date),
      'endDate': DateFormatters.apiDate(endDate ?? date),
      'recurring': recurring,
    };

/// Verdadero si el fin es anterior al inicio (el backend lo rechaza con `END_DATE_BEFORE_DATE`). Sin fin no hay nada que
/// comparar.
bool isEndBeforeStart(DateTime? date, DateTime? endDate) => date != null && endDate != null && endDate.isBefore(date);
