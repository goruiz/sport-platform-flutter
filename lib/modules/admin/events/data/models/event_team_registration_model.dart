import 'package:sport_platform/core/network/json_reader.dart';

/// La inscripción de un equipo en un evento (`GET /teams-events/by-event/{id}`). Su [id] es el de la inscripción, no el del equipo.
class EventTeamRegistration {
  final String id;
  final String teamId;
  final String teamName;

  const EventTeamRegistration({required this.id, required this.teamId, required this.teamName});

  factory EventTeamRegistration.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'inscripción');
    return EventTeamRegistration(
      id: reader.requiredString('id'),
      teamId: reader.requiredString('teamId'),
      teamName: reader.textOrEmpty('teamName'),
    );
  }
}
