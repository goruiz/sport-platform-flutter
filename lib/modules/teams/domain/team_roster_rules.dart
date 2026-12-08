import 'package:sport_platform/core/network/api_error_codes.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';

/// Por qué el backend rechazó invitar a alguien al equipo o sacar a un jugador de él (el `message` de su respuesta).
enum TeamRosterError {
  /// La categoría del equipo no admite a esa persona. No dice cuál es el motivo (género o edad de alguien que no es de quien
  /// invita), solo que no se puede.
  cannotInvite('CANNOT_INVITE'),

  /// Quien llama no es el dirigente de ese equipo.
  notAllowedForTeam('NOT_ALLOWED_FOR_TEAM'),

  /// Un equipo inactivo no recibe invitaciones.
  teamInactive('TEAM_INACTIVE');

  const TeamRosterError(this.backendCode);

  final String backendCode;

  String get translationKey => 'mobile.teams.roster.errors.$backendCode';

  /// El rechazo que dijo el backend; null si fue por otra cosa.
  static TeamRosterError? fromBackend(ApiErrorCodes codes) => codes.firstOf(values, (error) => error.backendCode);
}

/// A quién puede sacar del equipo el dirigente: a cualquiera menos a sí mismo (para irse está «Abandonar equipo», que además
/// avisa de lo que se pierde).
bool canTakeOutOfTeam({required bool isTeamManager, required PlayerModel member, required String myPlayerId}) =>
    isTeamManager && member.id != myPlayerId;

/// Cómo se llama a un jugador en pantalla: su nombre, o su correo si la cuenta aún no lo tiene.
String playerDisplayName(PlayerModel player) => player.fullName.trim().isEmpty ? player.email : player.fullName.trim();

/// El correo tal como se manda: sin los espacios que deja pegarlo de otra parte.
String normalizeInvitedEmail(String typed) => typed.trim();
