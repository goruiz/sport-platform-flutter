import 'package:sport_platform/core/network/json_reader.dart';

/// La inscripción de un equipo en un evento. Su [id] es el de la inscripción, no el del equipo: es el que se usa para quitarla.
class EventRegistration {
  final String id;
  final String teamId;
  final String teamName;
  final String eventId;

  /// El evento tiene más equipos de los que cubre el plan y este está entre los últimos inscritos: mientras siga inscrito no
  /// se puede generar el calendario. Quitarlo es posible.
  final bool isLockedByPlan;

  const EventRegistration({required this.id, required this.teamId, required this.teamName, required this.eventId, this.isLockedByPlan = false});

  factory EventRegistration.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'inscripción');
    return EventRegistration(
      id: reader.requiredString('id'),
      teamId: reader.requiredString('teamId'),
      teamName: reader.textOrEmpty('teamName'),
      eventId: reader.requiredString('eventId'),
      isLockedByPlan: reader.flag('lockedByPlan'),
    );
  }
}
