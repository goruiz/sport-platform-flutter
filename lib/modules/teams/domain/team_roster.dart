import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/shared/enums/category_eligibility_issue.dart';

/// Un equipo del jugador con su plantilla.
class TeamRoster {
  final TeamModel team;

  /// Si el jugador es capitán de ESTE equipo (puede serlo de uno y de otro no).
  final bool isCaptain;

  /// El jugador está en este equipo pero la categoría no lo deja jugar (género, edad o perfil incompleto), y por qué.
  final bool cannotPlay;
  final CategoryEligibilityIssue? categoryIssue;

  /// Los jugadores, con el capitán primero.
  final List<PlayerModel> members;

  const TeamRoster({
    required this.team,
    required this.isCaptain,
    required this.members,
    this.cannotPlay = false,
    this.categoryIssue,
  });

  /// El capitán del equipo, o null si no tiene (o no es visible para quien mira).
  PlayerModel? get captain {
    for (final member in members) {
      if (member.isCaptain) return member;
    }
    return null;
  }
}

/// Lo que muestra la pantalla Equipo: el jugador de la cuenta y cada uno de sus equipos, del último al que entró al más
/// antiguo.
class PlayerTeams {
  /// El jugador de la cuenta (uno de los jugadores de cada equipo): quien puede abandonarlos.
  final PlayerModel player;
  final List<TeamRoster> rosters;

  const PlayerTeams({required this.player, required this.rosters});

  List<String> get teamIds => [for (final roster in rosters) roster.team.id];

  /// El equipo con ese id; si no está (no debería pasar), el primero.
  TeamRoster rosterOf(String? teamId) => rosters.firstWhere((roster) => roster.team.id == teamId, orElse: () => rosters.first);
}
