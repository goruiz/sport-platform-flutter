import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/network/api_error_codes.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/teams/domain/team_roster_rules.dart';

/// Lo que el dirigente hace con la plantilla de su equipo: invitar jugadores y sacarlos. Cada acción devuelve la clave de
/// traducción de lo que salió mal, o null si salió bien, para que la pantalla solo decida cómo mostrarlo.
class TeamRosterActions {
  final PlayersService _players;

  const TeamRosterActions(this._players);

  /// Manda la invitación a [email]. La persona entra al equipo solo cuando la acepta.
  Future<String?> invite({required String teamId, required String email}) async {
    try {
      await _players.invite(email: normalizeInvitedEmail(email), teamId: teamId);
      return null;
    } catch (error, stackTrace) {
      AppLogger.error('TeamRosterActions.invite', error, stackTrace);
      return _problemKey(error, fallback: LocaleKeys.mobile_teams_roster_error);
    }
  }

  /// Saca al jugador del equipo [teamId]; sus otros equipos (de otras organizaciones) no se tocan.
  Future<String?> takeOut({required String teamId, required String playerId}) async {
    try {
      await _players.removeFromTeam(playerId, teamId: teamId);
      return null;
    } catch (error, stackTrace) {
      AppLogger.error('TeamRosterActions.takeOut', error, stackTrace);
      return _problemKey(error, fallback: LocaleKeys.mobile_teams_roster_remove_error);
    }
  }

  String _problemKey(Object error, {required String fallback}) =>
      TeamRosterError.fromBackend(ApiErrorCodes.of(error))?.translationKey ?? fallback;
}
