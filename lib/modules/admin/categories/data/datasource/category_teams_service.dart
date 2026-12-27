import 'package:de_rebote/core/network/api_endpoints.dart';
import 'package:de_rebote/core/network/dio_client.dart';
import 'package:de_rebote/core/network/response_parser.dart';
import 'package:de_rebote/modules/teams/data/models/team_model.dart';

/// Los equipos que hay en el sistema, para contar cuántos tiene cada categoría y mostrarlos. Solo lectura: gestionar equipos
/// es de su propia pantalla.
class CategoryTeamsService {
  final DioClient _client;

  CategoryTeamsService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<TeamModel>> getAllTeams() async {
    final response = await _client.get(ApiEndpoints.teams);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(TeamModel.fromJson).toList();
  }
}
