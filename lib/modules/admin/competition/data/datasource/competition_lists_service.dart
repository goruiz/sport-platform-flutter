import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_event.dart';
import 'package:sport_platform/modules/admin/competition/data/models/team_registration.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Las listas completas que arman las pantallas de solo lectura. El backend no tiene un resumen ni pagina estas listas, así
/// que las pantallas cuentan en el teléfono lo que necesitan. Nunca cambia nada. El backend ya limita cada lista a lo que
/// quien llama puede ver: un administrador solo recibe lo de su organización.
class CompetitionListsService {
  final DioClient _client;

  CompetitionListsService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<CompetitionEvent>> getEvents() => _getList(ApiEndpoints.events, CompetitionEvent.fromJson);

  Future<List<TeamModel>> getTeams() => _getList(ApiEndpoints.teams, TeamModel.fromJson);

  Future<List<TeamRegistration>> getRegistrations() => _getList(ApiEndpoints.teamsEventsRegistrations, TeamRegistration.fromJson);

  /// Todos los partidos de todos los eventos (cada uno trae `endsAt`, con el que se decide cuáles esperan su resultado).
  Future<List<MatchModel>> getMatches() => _getList(ApiEndpoints.matches, MatchModel.fromJson);

  Future<List<T>> _getList<T>(String path, T Function(Map<String, dynamic> json) parse) async {
    final response = await _client.get(path);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(parse).toList();
  }
}
