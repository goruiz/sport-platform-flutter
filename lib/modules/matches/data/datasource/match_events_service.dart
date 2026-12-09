import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/matches/data/models/match_event_model.dart';

/// La cronología de un partido. El jugador solo la lee; quien registra los goles y las tarjetas es el organizador, desde
/// el panel o desde el modo administrador de la app.
class MatchEventsService {
  final DioClient _client;

  MatchEventsService({DioClient? client}) : _client = client ?? DioClient();

  /// La cronología del partido, en el orden en que pasaron las cosas.
  Future<List<MatchEventModel>> getByMatch(String matchId) async {
    final response = await _client.get(ApiEndpoints.matchEventsByMatch(matchId));
    return ResponseParser.toList(response.data)
        .map((item) => MatchEventModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Registra un gol, una asistencia, una tarjeta, una falta o un cambio. El backend lo rechaza con un 400 si el equipo no
  /// juega el partido o el jugador no es de ese equipo.
  Future<MatchEventModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.matchEvents, data: request);
    return MatchEventModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado lógico: deja de listarse y de contar en las estadísticas.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.matchEventById(id));
}
