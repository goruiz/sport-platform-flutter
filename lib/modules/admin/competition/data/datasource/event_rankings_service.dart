import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/competition/data/models/standing_entry.dart';
import 'package:sport_platform/modules/rankings/data/datasource/player_stats_service.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';

/// La tabla de posiciones y lo que hizo cada jugador en un evento.
class EventRankings {
  /// Vacía en un formato de eliminación directa, que no tiene tabla.
  final List<StandingEntry> standings;
  final List<PlayerStatsModel> playerStats;

  const EventRankings({required this.standings, required this.playerStats});
}

class EventRankingsService {
  final DioClient _client;
  final PlayerStatsService _playerStats;

  EventRankingsService({DioClient? client, PlayerStatsService? playerStats})
      : _client = client ?? DioClient(),
        _playerStats = playerStats ?? PlayerStatsService();

  /// Lee las dos cosas a la vez: la pantalla las necesita juntas.
  Future<EventRankings> load(String eventId) async {
    final (standings, playerStats) = await (_getStandings(eventId), _playerStats.getByEvent(eventId)).wait;
    return EventRankings(standings: standings, playerStats: playerStats);
  }

  Future<List<StandingEntry>> _getStandings(String eventId) async {
    final response = await _client.get(ApiEndpoints.standingsByEvent(eventId));
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(StandingEntry.fromJson).toList();
  }
}
