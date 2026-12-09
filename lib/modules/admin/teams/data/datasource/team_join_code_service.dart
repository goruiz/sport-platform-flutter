import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_join_code_model.dart';

/// El código de un equipo. Solo lo lee o cambia un administrador (o quien creó el equipo) y el backend nunca lo incluye en el
/// propio equipo: por eso tiene sus propios endpoints.
class TeamJoinCodeService {
  final DioClient _client;

  TeamJoinCodeService({DioClient? client}) : _client = client ?? DioClient();

  Future<TeamJoinCodeModel> get(String teamId) async {
    final response = await _client.get(ApiEndpoints.teamJoinCode(teamId));
    return TeamJoinCodeModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Le da al equipo un código nuevo; el anterior deja de funcionar al instante.
  Future<TeamJoinCodeModel> generate(String teamId) async {
    final response = await _client.post(ApiEndpoints.teamJoinCode(teamId), data: <String, dynamic>{});
    return TeamJoinCodeModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Quita el código: nadie puede entrar al equipo con él.
  Future<TeamJoinCodeModel> disable(String teamId) async {
    final response = await _client.delete(ApiEndpoints.teamJoinCode(teamId));
    return TeamJoinCodeModel.fromJson(ResponseParser.toMap(response.data));
  }
}
