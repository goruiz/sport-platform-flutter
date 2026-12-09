import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_error_code.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_status.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Un jugador de la plantilla de un equipo, listo para dibujar: lo que decide la fila ya viene calculado.
class RosterRow {
  final PlayerModel player;
  final String fullName;

  /// Null cuando el estado (texto libre en el backend) no es uno de la plataforma; la fila lo muestra tal cual.
  final TeamPlayerStatus? status;
  final bool isCaptain;
  final bool isTeamAdmin;

  /// La clave del texto de por qué no puede jugar en la categoría de ESTE equipo; null si puede.
  final String? ineligibilityKey;

  const RosterRow({
    required this.player,
    required this.fullName,
    required this.status,
    required this.isCaptain,
    required this.isTeamAdmin,
    required this.ineligibilityKey,
  });

  bool get isIneligible => ineligibilityKey != null;
}

/// Cómo se relaciona con el equipo al que se le invita una persona encontrada por su correo.
enum TeamPlayerMembership {
  inThisTeam,
  inAnotherTeam,

  /// Ya juega en un equipo de otra organización: seguirá en él y además jugará en este.
  inAnotherOrganizationTeam,
  withoutTeam,
}

String fullNameOf(PlayerModel player) => '${player.firstName} ${player.lastName}'.trim();

/// La fila de [player] en la plantilla de [teamId]. La capitanía, la administración y la elegibilidad son de cada equipo: se
/// leen de la entrada de `teams` de ese equipo y, si el backend no la manda, de los datos generales del jugador.
RosterRow buildRosterRow(PlayerModel player, String teamId) {
  final entry = _entryFor(player, teamId);
  return RosterRow(
    player: player,
    fullName: fullNameOf(player),
    status: TeamPlayerStatus.parse(player.status),
    isCaptain: entry?.isCaptain ?? player.isCaptain,
    isTeamAdmin: entry?.isTeamAdmin ?? player.isTeamAdmin,
    ineligibilityKey: _ineligibilityKeyOf(entry),
  );
}

PlayerTeam? _entryFor(PlayerModel player, String teamId) {
  for (final team in player.teams) {
    if (team.teamId == teamId) return team;
  }
  return null;
}

/// Un jugador que no cumple la categoría sigue en la plantilla, pero no puede jugar. Sin entrada del equipo o sin dato (un
/// backend anterior a las reglas de categoría) se asume que puede.
String? _ineligibilityKeyOf(PlayerTeam? entry) {
  if (entry == null || !entry.cannotPlay) return null;
  return eligibilityKeyOf(entry.categoryIneligibility);
}

/// Primero el capitán, luego los administradores del equipo y luego por nombre, sin importar tildes ni mayúsculas.
int compareRosterRows(RosterRow first, RosterRow second) {
  if (first.isCaptain != second.isCaptain) return first.isCaptain ? -1 : 1;
  if (first.isTeamAdmin != second.isTeamAdmin) return first.isTeamAdmin ? -1 : 1;
  return foldForComparison(first.fullName).compareTo(foldForComparison(second.fullName));
}

List<RosterRow> buildRoster(List<PlayerModel> players, String teamId) =>
    players.map((player) => buildRosterRow(player, teamId)).toList()..sort(compareRosterRows);

/// Cuántos jugadores hay en cada estado (lo que anuncian las fichas del filtro). Uno de estado desconocido cuenta solo en el
/// total.
class RosterStatusCounts {
  final int total;
  final int active;
  final int inactive;

  const RosterStatusCounts({required this.total, required this.active, required this.inactive});

  int of(TeamPlayerStatus? status) => switch (status) {
        TeamPlayerStatus.active => active,
        TeamPlayerStatus.inactive => inactive,
        null => total,
      };
}

RosterStatusCounts countRosterByStatus(List<RosterRow> rows) => RosterStatusCounts(
      total: rows.length,
      active: rows.where((row) => row.status == TeamPlayerStatus.active).length,
      inactive: rows.where((row) => row.status == TeamPlayerStatus.inactive).length,
    );

/// Los jugadores en [status], o todos si es null (la ficha «Todos»).
List<RosterRow> filterRosterByStatus(List<RosterRow> rows, TeamPlayerStatus? status) =>
    status == null ? rows : rows.where((row) => row.status == status).toList();

/// El equipo que el jugador ya tiene en la organización de [team]. Juega en uno por organización, así que aceptar una
/// invitación a [team] reemplaza ese. Los equipos del propietario no tienen organización y cuentan como una sola.
PlayerTeam? findTeamInSameOrganization(PlayerModel player, TeamModel team) {
  for (final playerTeam in player.teams) {
    if (playerTeam.teamId != team.id && playerTeam.organizationId == team.organizationId) return playerTeam;
  }
  return null;
}

/// Los equipos del jugador en otras organizaciones: una invitación a [team] no los toca.
List<PlayerTeam> listTeamsInOtherOrganizations(PlayerModel player, TeamModel team) =>
    player.teams.where((playerTeam) => playerTeam.organizationId != team.organizationId).toList();

/// Qué le pasaría al jugador si acepta la invitación a [team]: nada (ya está), reemplazar el equipo que tiene en su
/// organización, o sumar este junto a los de otras organizaciones.
TeamPlayerMembership membershipOf(PlayerModel player, TeamModel team) {
  // Sus equipos están ocultos (son de otras organizaciones): juega en otro lado y eso se queda.
  if (player.inTeamOfAnotherOrganization) return TeamPlayerMembership.inAnotherOrganizationTeam;
  if (player.teams.isEmpty) {
    // Un backend anterior, que solo dice `teamId`, da un solo equipo que siempre se reemplaza.
    final teamId = player.teamId;
    if (teamId == null || teamId.isEmpty) return TeamPlayerMembership.withoutTeam;
    return teamId == team.id ? TeamPlayerMembership.inThisTeam : TeamPlayerMembership.inAnotherTeam;
  }
  if (player.teams.any((playerTeam) => playerTeam.teamId == team.id)) return TeamPlayerMembership.inThisTeam;
  return findTeamInSameOrganization(player, team) != null
      ? TeamPlayerMembership.inAnotherTeam
      : TeamPlayerMembership.inAnotherOrganizationTeam;
}
