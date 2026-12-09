import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/holidays/domain/recurring_day.dart';

/// Un descanso o feriado: un día, o varios seguidos, en que no se programan partidos. El calendario automático los omite.
class HolidayModel extends RecurringDay {
  final String id;
  final String name;

  /// [endDate] siempre viene (igual a [date] si dura un solo día), por eso aquí no es nulo.
  const HolidayModel({required this.id, required this.name, required super.date, required DateTime super.endDate, required super.recurring});

  /// El último día; igual al primero si dura un solo día.
  DateTime get lastDay => endDate ?? date;

  factory HolidayModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'descanso');
    final date = _readDay(reader, 'date');
    return HolidayModel(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      date: date,
      // Un backend anterior a los rangos no manda el fin: es un solo día.
      endDate: reader.optionalString('endDate') == null ? date : _readDay(reader, 'endDate'),
      recurring: reader.flag('recurring'),
    );
  }

  static DateTime _readDay(JsonReader reader, String field) {
    final text = reader.requiredString(field);
    try {
      return parseApiDay(text);
    } on FormatException {
      throw MalformedResponseException(resource: reader.resource, field: field, problem: 'no es una fecha: «$text»');
    }
  }
}
