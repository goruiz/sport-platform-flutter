import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_statistics_model.dart';

/// Las estadísticas de una cuenta. Pertenecen al jugador, y una cuenta es su jugador por el correo que comparten: primero se
/// busca al jugador y luego se leen sus totales.
class UserStatisticsService {
  final DioClient _client;

  UserStatisticsService({DioClient? client}) : _client = client ?? DioClient();

  /// Null si la cuenta no tiene jugador (la creó el panel y nunca se registró en la app) o es de un equipo que quien mira no
  /// ve: **un 404 es una respuesta**, no un fallo. Cualquier otro error se lanza.
  Future<UserStatisticsModel?> getByEmail(String email) async {
    final player = await _findPlayer(email);
    if (player == null) return null;
    return _readTotals(player);
  }

  Future<_PlayerOfAccount?> _findPlayer(String email) async {
    try {
      final response = await _client.get(ApiEndpoints.playersSearch, queryParams: {'email': email.trim().toLowerCase()});
      final reader = JsonReader(ResponseParser.toMap(response.data), resource: 'jugador');
      return _PlayerOfAccount(id: reader.requiredString('id'), teamName: reader.optionalString('teamName'));
    } catch (error) {
      if (AdminFailure.of(error).isNotFound) return null;
      rethrow;
    }
  }

  Future<UserStatisticsModel?> _readTotals(_PlayerOfAccount player) async {
    try {
      final response = await _client.get(ApiEndpoints.playerTotals(player.id));
      return UserStatisticsModel(teamName: player.teamName, totals: PlayerTotalsModel.fromJson(ResponseParser.toMap(response.data)));
    } catch (error) {
      if (AdminFailure.of(error).isNotFound) return null;
      rethrow;
    }
  }
}

class _PlayerOfAccount {
  final String id;
  final String? teamName;

  const _PlayerOfAccount({required this.id, required this.teamName});
}
