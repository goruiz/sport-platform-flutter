import 'package:sport_platform/modules/matches/data/models/match_model.dart';

/// El resultado que el administrador escribe en la fila de un partido antes de guardarlo (con los demás, de una vez).
class MatchResultDraft {
  final int homeScore;
  final int awayScore;

  /// La tanda de penales de un empate; los dos o ninguno (el backend rechaza uno solo).
  final int? homePenaltyScore;
  final int? awayPenaltyScore;

  const MatchResultDraft({required this.homeScore, required this.awayScore, this.homePenaltyScore, this.awayPenaltyScore});

  /// Lo que se envía: solo el marcador y, si los hay, los penales (los datos de un partido que empezó ya no cambian).
  Map<String, dynamic> toRequest() => {
        'homeScore': homeScore,
        'awayScore': awayScore,
        if (homePenaltyScore != null && awayPenaltyScore != null) ...{'homePenaltyScore': homePenaltyScore, 'awayPenaltyScore': awayPenaltyScore},
      };

  /// El borrador es el resultado que el partido ya tiene: no hay nada que guardar.
  bool isSameAs(MatchModel match) =>
      homeScore == match.homeScore &&
      awayScore == match.awayScore &&
      homePenaltyScore == match.homePenaltyScore &&
      awayPenaltyScore == match.awayPenaltyScore;

  @override
  bool operator ==(Object other) =>
      other is MatchResultDraft &&
      other.homeScore == homeScore &&
      other.awayScore == awayScore &&
      other.homePenaltyScore == homePenaltyScore &&
      other.awayPenaltyScore == awayPenaltyScore;

  @override
  int get hashCode => Object.hash(homeScore, awayScore, homePenaltyScore, awayPenaltyScore);
}

/// Los goles de los dos equipos son iguales: un resultado que quizá necesite una tanda de penales para tener ganador.
bool isLevelScore(int? homeScore, int? awayScore) => homeScore != null && awayScore != null && homeScore == awayScore;

/// Las casillas de penales se ofrecen con un marcador empatado cuando la configuración de la organización permite penales.
bool showsPenaltyBoxes({required int? homeScore, required int? awayScore, required bool penaltiesEnabled}) =>
    penaltiesEnabled && isLevelScore(homeScore, awayScore);

/// Cómo quedó lo escrito en las casillas.
enum ResultDraftStatus {
  /// Falta un marcador, o no es un número entero desde 0: no hay nada que guardar.
  incomplete,

  /// Solo se escribió uno de los dos penales: el backend necesita los dos (o ninguno).
  penaltiesIncomplete,
  ready,
}

class ResultDraftReading {
  final ResultDraftStatus status;
  final MatchResultDraft? draft;

  const ResultDraftReading(this.status, [this.draft]);
}

/// Lee lo que hay en las cuatro casillas. Los penales solo cuentan mientras se ofrecen (marcador empatado y reglas que los
/// permiten): si no, se ignoran aunque haya algo escrito.
ResultDraftReading readResultDraft({
  required String homeText,
  required String awayText,
  required String homePenaltyText,
  required String awayPenaltyText,
  required bool penaltiesEnabled,
}) {
  final home = _parseScore(homeText);
  final away = _parseScore(awayText);
  if (home == null || away == null) return const ResultDraftReading(ResultDraftStatus.incomplete);
  if (!showsPenaltyBoxes(homeScore: home, awayScore: away, penaltiesEnabled: penaltiesEnabled)) {
    return ResultDraftReading(ResultDraftStatus.ready, MatchResultDraft(homeScore: home, awayScore: away));
  }
  final homePenalties = _parseScore(homePenaltyText);
  final awayPenalties = _parseScore(awayPenaltyText);
  final hasHome = homePenaltyText.trim().isNotEmpty;
  final hasAway = awayPenaltyText.trim().isNotEmpty;
  if (hasHome != hasAway || (hasHome && (homePenalties == null || awayPenalties == null))) {
    return const ResultDraftReading(ResultDraftStatus.penaltiesIncomplete);
  }
  return ResultDraftReading(
    ResultDraftStatus.ready,
    MatchResultDraft(homeScore: home, awayScore: away, homePenaltyScore: homePenalties, awayPenaltyScore: awayPenalties),
  );
}

/// Un número entero desde 0; null si está vacío o no lo es.
int? _parseScore(String text) {
  final value = int.tryParse(text.trim());
  return value != null && value >= 0 ? value : null;
}
