import 'package:dio/dio.dart';
import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';

/// La plantilla de un equipo vista por el administrador: quién juega, cómo entra uno nuevo (siempre por invitación, que el
/// jugador acepta en la app) y el mantenimiento que hace el administrador (capitán, administrador del equipo, activo o
/// inactivo y sacar a alguien del equipo).
class TeamRosterService {
  final DioClient _client;
  final PlayersService _players;

  TeamRosterService({DioClient? client, PlayersService? players})
      : _client = client ?? DioClient(),
        _players = players ?? PlayersService(client: client);

  /// Los jugadores activos del equipo; un equipo sin jugadores responde una lista vacía.
  Future<List<PlayerModel>> getByTeam(String teamId) => _players.getByTeamId(teamId);

  /// El jugador registrado con exactamente este correo, o null si no hay (un 404 es una respuesta, no un fallo).
  Future<PlayerModel?> findByEmail(String email) async {
    try {
      final response = await _client.get(ApiEndpoints.playersSearch, queryParams: {'email': email});
      return PlayerModel.fromJson(ResponseParser.toMap(response.data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Invita a un jugador ya registrado: le llega un correo y entra al equipo solo si acepta la invitación en la app.
  Future<void> inviteRegisteredPlayer({required String email, required String teamId}) async {
    await _client.post(ApiEndpoints.playersInvite, data: {'email': email, 'teamId': teamId});
  }

  /// Envía el enlace de registro de la app a un correo desconocido; la persona entra al equipo al registrarse.
  Future<void> inviteToRegister({required String email, required String teamId}) => _players.invite(email: email, teamId: teamId);

  /// Designa al capitán de un equipo (el anterior cede el puesto) o le quita la capitanía. Se dice el equipo porque quien
  /// juega en varios es capitán de cada uno por separado.
  Future<PlayerModel> setCaptain(String playerId, {required bool isCaptain, required String teamId}) async {
    final response = await _client.patch(ApiEndpoints.playerCaptain(playerId), data: {'isCaptain': isCaptain, 'teamId': teamId});
    return PlayerModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Nombra o quita al administrador de un equipo. Puede haber varios y nadie cede el puesto a otro.
  Future<PlayerModel> setTeamAdmin(String playerId, {required bool isTeamAdmin, required String teamId}) async {
    final response = await _client.patch(ApiEndpoints.playerTeamAdmin(playerId), data: {'isTeamAdmin': isTeamAdmin, 'teamId': teamId});
    return PlayerModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Marca al jugador activo o inactivo. El estado es del jugador, no de un equipo: cambia en todos los suyos.
  Future<PlayerModel> updateStatus(String playerId, String status) async {
    final response = await _client.patch(ApiEndpoints.playerStatus(playerId), data: {'status': status});
    return PlayerModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Saca al jugador de un equipo (su capitanía de él se va con él).
  Future<PlayerModel> removeFromTeam(String playerId, String teamId) => _players.removeFromTeam(playerId, teamId: teamId);
}
