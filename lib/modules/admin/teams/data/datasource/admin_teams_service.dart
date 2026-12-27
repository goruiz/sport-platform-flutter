import 'package:de_rebote/core/network/api_endpoints.dart';
import 'package:de_rebote/core/network/dio_client.dart';
import 'package:de_rebote/core/network/response_parser.dart';
import 'package:de_rebote/modules/teams/data/models/team_model.dart';

/// El CRUD de equipos del administrador. Cada uno recibe del backend solo los de su organización; el propietario, todos.
class AdminTeamsService {
  final DioClient _client;

  AdminTeamsService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<TeamModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.teams);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(TeamModel.fromJson).toList();
  }

  Future<TeamModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.teams, data: request);
    return TeamModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<TeamModel> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.teamById(id), data: request);
    return TeamModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado lógico: libera el nombre, pero no toca las inscripciones a eventos ni los jugadores del equipo.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.teamById(id));
}
