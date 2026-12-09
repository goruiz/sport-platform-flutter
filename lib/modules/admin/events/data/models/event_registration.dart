import 'package:sport_platform/core/network/json_reader.dart';

/// La inscripción de un equipo en un evento. Su [id] es el de la inscripción, no el del equipo: es el que se usa para quitarla.
class EventRegistration {
  final String id;
  final String teamId;
  final String teamName;
  final String eventId;

  const EventRegistration({required this.id, required this.teamId, required this.teamName, required this.eventId});

  factory EventRegistration.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'inscripción');
    return EventRegistration(
      id: reader.requiredString('id'),
      teamId: reader.requiredString('teamId'),
      teamName: reader.textOrEmpty('teamName'),
      eventId: reader.requiredString('eventId'),
    );
  }
}
