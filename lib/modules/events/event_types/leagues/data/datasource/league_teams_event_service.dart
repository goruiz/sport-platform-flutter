import 'package:de_rebote/core/network/api_endpoints.dart';
import 'package:de_rebote/core/network/dio_client.dart';
import 'package:de_rebote/core/network/response_parser.dart';
import 'package:de_rebote/modules/events/event_types/leagues/domain/repositories/i_league_teams_repository.dart';
import '../models/team_event_model.dart';

class LeagueTeamsEventService implements ILeagueTeamsRepository {
  final DioClient _client = DioClient();

  @override
  Future<List<TeamEventModel>> getByEvent(String eventId) async {
    final response = await _client.get(ApiEndpoints.teamsEventsByEvent(eventId));
    return ResponseParser.toList(response.data)
        .map((e) => TeamEventModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
