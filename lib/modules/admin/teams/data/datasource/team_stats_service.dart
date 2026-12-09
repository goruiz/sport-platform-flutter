import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_stats_model.dart';

/// Lo que ha hecho un equipo: sus totales, sus partidos y cómo le fue a sus jugadores con él.
class TeamStatsService {
  final DioClient _client;

  TeamStatsService({DioClient? client}) : _client = client ?? DioClient();

  Future<TeamStatsModel> getStats(String teamId) async {
    final response = await _client.get(ApiEndpoints.teamStats(teamId));
    return TeamStatsModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Una página de los partidos del equipo, el más reciente primero (el backend nunca responde más que su tamaño máximo).
  Future<PageResult<TeamMatchHistoryModel>> getMatches(String teamId, {required int page, required int size}) async {
    final response = await _client.get(ApiEndpoints.teamMatchesHistory(teamId), queryParams: {'page': page, 'size': size});
    return PageResult.fromJson(ResponseParser.toMap(response.data), TeamMatchHistoryModel.fromJson, resource: 'partidos del equipo');
  }

  /// Los jugadores del equipo con lo que hicieron con él, la plantilla actual incluida aunque sea con ceros.
  Future<List<TeamPlayerStatsModel>> getPlayers(String teamId) async {
    final response = await _client.get(ApiEndpoints.teamPlayerStats(teamId));
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(TeamPlayerStatsModel.fromJson).toList();
  }
}
