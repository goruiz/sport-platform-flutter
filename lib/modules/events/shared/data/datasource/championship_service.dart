import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';

/// El campeonato de un evento. Leerlo lo puede hacer cualquiera; las tres acciones son del organizador y cada una
/// responde con el campeonato completo tal como quedó, así quien las llama solo tiene que mostrar la respuesta.
class ChampionshipService {
  final DioClient _client;

  ChampionshipService({DioClient? client}) : _client = client ?? DioClient();

  Future<ChampionshipModel> getByEvent(String eventId) async {
    final response = await _client.get(ApiEndpoints.championshipByEvent(eventId));
    return ChampionshipModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Sortea los equipos en los grupos (un sorteo nuevo reemplaza al anterior mientras no existan los partidos de grupos).
  Future<ChampionshipModel> drawGroups(String eventId) async {
    final response = await _client.post(ApiEndpoints.championshipDrawGroups(eventId));
    return ChampionshipModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// El siguiente paso: todo el calendario de una liga o de la fase de grupos, o la siguiente ronda del suizo, de una
  /// eliminatoria o de la doble eliminación. Mientras no haya nada que generar el backend lo rechaza con un código.
  Future<ChampionshipModel> generateNext(String eventId) async {
    final response = await _client.post(ApiEndpoints.championshipNext(eventId));
    return ChampionshipModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Dice qué equipo avanza de un cruce que terminó empatado; [matchId] es el partido que cierra el cruce.
  Future<ChampionshipModel> setAdvancingTeam({required String eventId, required String matchId, required String teamId}) async {
    final response = await _client.patch(ApiEndpoints.championshipAdvancingTeam(eventId, matchId), data: {'teamId': teamId});
    return ChampionshipModel.fromJson(ResponseParser.toMap(response.data));
  }
}
