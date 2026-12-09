import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_registration.dart';

/// Los equipos inscritos en un evento. Los datos del equipo se gestionan en su propia pantalla.
class EventRegistrationsService {
  final DioClient _client;

  EventRegistrationsService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<EventRegistration>> getByEvent(String eventId) async {
    final response = await _client.get(ApiEndpoints.teamsEventsByEvent(eventId));
    return _toRegistrations(response.data);
  }

  /// Las inscripciones de todos los eventos, para contar el avance de cada uno.
  Future<List<EventRegistration>> getAll() async {
    final response = await _client.get(ApiEndpoints.teamsEventsRegistrations);
    return _toRegistrations(response.data);
  }

  /// El backend no revisa duplicados: quien lo usa solo ofrece los equipos que aún no están. Un equipo inactivo lo rechaza
  /// con un 400 `TEAM_INACTIVE`.
  Future<EventRegistration> add({required String teamId, required String eventId}) async {
    final response = await _client.post(ApiEndpoints.teamsEventsRegistrations, data: {'teamId': teamId, 'eventId': eventId});
    return EventRegistration.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado lógico de la inscripción (su id, no el del equipo); los partidos del equipo en el evento no se tocan.
  Future<void> remove(String registrationId) => _client.delete(ApiEndpoints.teamsEventsById(registrationId));

  List<EventRegistration> _toRegistrations(dynamic raw) =>
      ResponseParser.toList(raw).whereType<Map<String, dynamic>>().map(EventRegistration.fromJson).toList();
}
