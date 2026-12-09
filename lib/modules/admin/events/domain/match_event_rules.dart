import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/matches/data/models/match_event_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/enums/match_event_type.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/shared/widgets/initials_avatar.dart';

/// Los límites del formulario de «Eventos del partido».
class MatchEventLimits {
  /// El último minuto que se acepta (incluye el descuento y la prórroga).
  static const int maxMinute = 150;

  /// Desde cuántos jugadores la plantilla ofrece un buscador: con menos, encontrar un nombre a ojo es más rápido.
  static const int rosterSearchMinPlayers = 8;
}

/// Lo que el formulario pregunta según el tipo y lo que dice el botón que lo registra.
extension MatchEventTypeFormTexts on MatchEventType {
  /// La pregunta del paso del jugador («¿Quién marcó el gol?»); en un cambio es sobre quien entra.
  String get playerQuestionKey => switch (this) {
        MatchEventType.goal => LocaleKeys.admin_event_matches_events_player_questions_goal,
        MatchEventType.assist => LocaleKeys.admin_event_matches_events_player_questions_assist,
        MatchEventType.yellowCard => LocaleKeys.admin_event_matches_events_player_questions_yellow_card,
        MatchEventType.redCard => LocaleKeys.admin_event_matches_events_player_questions_red_card,
        MatchEventType.foul => LocaleKeys.admin_event_matches_events_player_questions_foul,
        MatchEventType.substitution => LocaleKeys.admin_event_matches_events_player_questions_substitution_in,
      };

  /// Lo que dice el botón de registrar («Registrar gol»).
  String get submitLabelKey => switch (this) {
        MatchEventType.goal => LocaleKeys.admin_event_matches_events_submit_goal,
        MatchEventType.assist => LocaleKeys.admin_event_matches_events_submit_assist,
        MatchEventType.yellowCard => LocaleKeys.admin_event_matches_events_submit_yellow_card,
        MatchEventType.redCard => LocaleKeys.admin_event_matches_events_submit_red_card,
        MatchEventType.foul => LocaleKeys.admin_event_matches_events_submit_foul,
        MatchEventType.substitution => LocaleKeys.admin_event_matches_events_submit_substitution,
      };
}

/// Una línea de la cronología lista para dibujarse.
class MatchEventRow {
  final MatchEventModel event;

  /// Null si el backend trae un tipo que esta versión de la app no conoce.
  final MatchEventType? type;

  /// En un cambio, quien entra.
  final String? playerName;

  /// Solo en un cambio: quien sale.
  final String? replacedPlayerName;
  final String teamName;

  /// «23'»; vacío si el evento no tiene minuto.
  final String minuteLabel;

  const MatchEventRow({
    required this.event,
    required this.type,
    required this.playerName,
    required this.replacedPlayerName,
    required this.teamName,
    required this.minuteLabel,
  });
}

/// Una línea de la cronología. [playerName] es null cuando el jugador se borró después de jugar (la pantalla escribe «Jugador
/// desconocido»).
MatchEventRow buildMatchEventRow(MatchEventModel event, {required MatchModel match, required String homeTeamName, required String awayTeamName}) {
  final playerName = event.playerName?.trim();
  final replacedName = event.replacedPlayerName?.trim();
  return MatchEventRow(
    event: event,
    type: event.type,
    playerName: playerName == null || playerName.isEmpty ? null : playerName,
    replacedPlayerName: !event.isSubstitution ? null : (replacedName == null || replacedName.isEmpty ? null : replacedName),
    teamName: event.teamId == match.homeTeamId ? homeTeamName : awayTeamName,
    minuteLabel: event.minute == null ? '' : "${event.minute}'",
  );
}

/// El equipo del partido que juega de este lado.
String teamIdOfSide(MatchModel match, MatchSide side) => side == MatchSide.home ? match.homeTeamId : match.awayTeamId;

/// Un jugador de la plantilla, como lo toca el administrador para decir quién lo hizo.
class MatchPlayerOption {
  final String id;
  final String label;

  /// Las letras de su círculo («AL» para Ana López).
  final String initials;

  const MatchPlayerOption({required this.id, required this.label, required this.initials});
}

/// «Ana López»; un jugador registrado sin nombre se muestra por su correo.
String describeRosterPlayer(PlayerModel player) {
  final fullName = '${player.firstName} ${player.lastName}'.trim();
  return fullName.isEmpty ? player.email : fullName;
}

/// La plantilla como la toca el administrador: en orden alfabético y con las letras de cada círculo.
List<MatchPlayerOption> buildPlayerOptions(List<PlayerModel> players) {
  final options = [
    for (final player in players)
      MatchPlayerOption(id: player.id, label: describeRosterPlayer(player), initials: InitialsAvatar.initialsOf(describeRosterPlayer(player))),
  ];
  options.sort((a, b) => foldForComparison(a.label).compareTo(foldForComparison(b.label)));
  return options;
}

/// Los jugadores cuyo nombre contiene lo escrito (sin tildes ni mayúsculas); todos si no se escribió nada.
List<MatchPlayerOption> filterPlayerOptions(List<MatchPlayerOption> options, String query) {
  final wanted = foldForComparison(query.trim());
  if (wanted.isEmpty) return options;
  return options.where((option) => foldForComparison(option.label).contains(wanted)).toList();
}

/// El evento puede registrarse: todo tipo necesita al jugador y un cambio también al que sale (otro distinto: el backend
/// rechaza al mismo jugador en los dos lados).
bool hasRequiredPlayers(MatchEventType type, {required String? playerId, required String? replacedPlayerId}) {
  if (playerId == null || playerId.isEmpty) return false;
  if (type != MatchEventType.substitution) return true;
  return replacedPlayerId != null && replacedPlayerId.isNotEmpty && replacedPlayerId != playerId;
}

/// El minuto movido [delta] y mantenido entre 0 y [MatchEventLimits.maxMinute]; sin minuto, subir empieza en [delta].
int? nudgeMinute(int? minute, int delta) {
  if (minute == null) return delta > 0 ? delta.clamp(0, MatchEventLimits.maxMinute) : null;
  return (minute + delta).clamp(0, MatchEventLimits.maxMinute);
}

/// Lo que se envía al registrar. Una nota en blanco no viaja (el backend guardaría el texto vacío) y quien sale solo viaja en
/// un cambio: la elección de un tipo anterior no debe llegar al backend.
Map<String, dynamic> buildCreateMatchEventRequest({
  required String matchId,
  required MatchEventType type,
  required String teamId,
  required String playerId,
  String? replacedPlayerId,
  int? minute,
  String notes = '',
}) {
  final note = notes.trim();
  return {
    'matchId': matchId,
    'playerId': playerId,
    'teamId': teamId,
    'eventType': type.apiValue,
    'minute': minute,
    'notes': note.isEmpty ? null : note,
    if (type == MatchEventType.substitution && replacedPlayerId != null && replacedPlayerId.isNotEmpty) 'replacedPlayerId': replacedPlayerId,
  };
}
