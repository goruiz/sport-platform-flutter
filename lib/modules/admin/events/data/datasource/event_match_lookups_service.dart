import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_holiday_model.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_team_registration_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Lo que la pestaña de partidos lee además de los partidos: los equipos inscritos en el evento, el catálogo de equipos (para
/// nombrar uno que ya no está inscrito), los feriados y si las reglas de la organización permiten definir un empate por
/// penales. Solo lectura: inscribir equipos y administrar feriados es de sus propias pantallas.
class EventMatchLookupsService {
  final DioClient _client;

  EventMatchLookupsService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<EventTeamRegistration>> getRegisteredTeams(String eventId) async {
    final response = await _client.get(ApiEndpoints.teamsEventsByEvent(eventId));
    return _objects(response.data).map(EventTeamRegistration.fromJson).toList();
  }

  Future<List<TeamModel>> getTeams() async {
    final response = await _client.get(ApiEndpoints.teams);
    return _objects(response.data).map(TeamModel.fromJson).toList();
  }

  Future<List<EventHolidayModel>> getHolidays() async {
    final response = await _client.get(ApiEndpoints.holidays);
    return _objects(response.data).map(EventHolidayModel.fromJson).toList();
  }

  /// Si un resultado empatado puede definirse por penales. Se lee por evento porque son las reglas de **la organización del
  /// evento**, que para el propietario no son las suyas.
  Future<bool> getPenaltiesEnabled(String eventId) async {
    final response = await _client.get(ApiEndpoints.eventMatchRules(eventId));
    return JsonReader(ResponseParser.toMap(response.data), resource: 'reglas de partidos').flag('penaltiesEnabled');
  }

  Iterable<Map<String, dynamic>> _objects(dynamic raw) => ResponseParser.toList(raw).whereType<Map<String, dynamic>>();
}
