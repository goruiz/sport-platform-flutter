import 'package:sport_platform/core/network/json_reader.dart';

/// Un día (o varios seguidos) sin partidos, que puede repetirse cada año. Solo lo que esta pantalla necesita del feriado: el
/// calendario automático los omite y la lista marca los partidos que caen en uno.
class EventHolidayModel {
  final String id;
  final String name;

  /// El primer día. Si se repite cada año solo cuentan su mes y su día.
  final DateTime date;

  /// El último día (incluido); igual a [date] si dura uno solo.
  final DateTime endDate;
  final bool recurring;

  const EventHolidayModel({required this.id, required this.name, required this.date, required this.endDate, required this.recurring});

  factory EventHolidayModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'feriado');
    final date = reader.requiredDateTime('date');
    return EventHolidayModel(
      id: reader.requiredString('id'),
      name: reader.textOrEmpty('name'),
      date: date,
      // Un backend que no manda el fin lo trata como un solo día.
      endDate: reader.optionalDateTime('endDate') ?? date,
      recurring: reader.flag('recurring'),
    );
  }
}
