import 'package:sport_platform/core/network/json_reader.dart';

/// La inscripción de un equipo en un evento (`GET /teams-events`). Su `id` es el de la inscripción, no el del equipo.
class TeamRegistration {
  final String id;
  final String teamId;
  final String eventId;

  const TeamRegistration({required this.id, required this.teamId, required this.eventId});

  factory TeamRegistration.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'inscripción');
    return TeamRegistration(
      id: reader.requiredString('id'),
      teamId: reader.requiredString('teamId'),
      eventId: reader.requiredString('eventId'),
    );
  }
}
