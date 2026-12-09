import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/events/domain/admin_text.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_section.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/championship_action.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/championship_phase.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/match_stage.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/phase_status.dart';
import 'package:sport_platform/modules/admin/events/domain/group_letter.dart';

/// Lo que la tarjeta del «siguiente paso» muestra y permite.
class NextStepView {
  final StatusTone tone;
  final AdminText message;

  /// El texto del botón que hace el paso; null si no hay nada que pulsar (esperar resultados, campeonato terminado…).
  final AdminText? runLabel;

  /// El botón funciona: el calendario ya está configurado.
  final bool canRun;

  /// El paso necesita antes la configuración del calendario (días, hora, duración y descanso).
  final bool needsCalendarSetup;

  const NextStepView({required this.tone, required this.message, this.runLabel, this.canRun = false, this.needsCalendarSetup = false});
}

/// Una columna de la llave: una ronda de la eliminatoria con los cruces que ya se conocen y cuántos tendrá.
class KnockoutColumn {
  final int roundNumber;
  final AdminText label;
  final int expectedTies;
  final List<TieModel> ties;

  /// Solo en la última columna y si el formato tiene tercer puesto y ya se generó.
  final TieModel? thirdPlace;

  const KnockoutColumn({required this.roundNumber, required this.label, required this.expectedTies, required this.ties, this.thirdPlace});

  /// Cuántos cruces faltan por generarse: se dibujan como huecos «Por definir» para ver el camino hasta la final.
  int get missingTies => expectedTies > ties.length ? expectedTies - ties.length : 0;
}

bool hasEliminationPhase(ChampionshipModel championship) => championship.phases.any((state) => state.phase.isElimination);

bool hasPhase(ChampionshipModel championship, ChampionshipPhase phase) => championship.phases.any((state) => state.phase == phase);

bool hasPointsTable(ChampionshipModel championship) => championship.tables.isNotEmpty;

/// Los grupos se pueden sortear (otra vez) mientras la fase de grupos no tiene partidos.
bool canDrawGroups(ChampionshipModel championship) {
  final groupStage = championship.phases.where((state) => state.phase == ChampionshipPhase.groups).firstOrNull;
  return groupStage?.status == PhaseStatus.ready && championship.nextStep?.action != ChampionshipAction.notEnoughTeams;
}

/// El partido que cierra un cruce: el de vuelta o el único. El equipo que avanza se registra en él.
LegModel findDecidingLeg(TieModel tie) =>
    tie.legs.reduce((deciding, leg) => (leg.legNumber ?? 0) >= (deciding.legNumber ?? 0) ? leg : deciding);

bool isAdvancingPosition(int position, int? teamsAdvancingPerTable) => teamsAdvancingPerTable != null && position <= teamsAdvancingPerTable;

// ---------------------------------------------------------------- vistas

/// Las vistas que valen la pena para este campeonato, en el orden en que se muestran.
List<ChampionshipSection> listChampionshipSections(ChampionshipModel championship) => [
      if (hasPointsTable(championship)) ChampionshipSection.tables,
      if (hasEliminationPhase(championship)) ChampionshipSection.bracket,
      if (listMatchdayRounds(championship).isNotEmpty) ChampionshipSection.rounds,
    ];

/// La vista con que abrir: la llave cuando una eliminatoria ya empezó; si no, la primera que haya.
ChampionshipSection? pickDefaultSection(ChampionshipModel championship) {
  final sections = listChampionshipSections(championship);
  final eliminationHasStarted = championship.phases.any(
    (state) => state.phase.isElimination && (state.status == PhaseStatus.inProgress || state.status == PhaseStatus.finished),
  );
  if (eliminationHasStarted && sections.contains(ChampionshipSection.bracket)) return ChampionshipSection.bracket;
  return sections.firstOrNull;
}

/// La vista que el administrador eligió mientras siga existiendo; si no, la de por defecto.
ChampionshipSection? resolveActiveSection(ChampionshipModel championship, ChampionshipSection? picked) =>
    picked != null && listChampionshipSections(championship).contains(picked) ? picked : pickDefaultSection(championship);

// ---------------------------------------------------------------- rondas y tablas

/// El título de una tabla de puntos: la letra del grupo, la clasificación suiza o la tabla de la liga.
AdminText describeTable(ChampionshipTableModel table) => switch (table.phase) {
      ChampionshipPhase.groups => (key: LocaleKeys.admin_championship_tables_title_group, args: {'group': groupLetter(table.groupNumber ?? 0)}),
      ChampionshipPhase.swiss => plainText(LocaleKeys.admin_championship_tables_title_swiss),
      _ => plainText(LocaleKeys.admin_championship_tables_title_league),
    };

/// El título de una ronda de una tabla de puntos, del suizo o de la doble eliminación.
AdminText describeRound(ChampionshipRoundModel round) => switch (round.phase) {
      ChampionshipPhase.league => round.roundNumber == 0
          ? plainText(LocaleKeys.admin_championship_rounds_league_unnumbered)
          : (key: LocaleKeys.admin_championship_rounds_league_matchday, args: {'round': '${round.roundNumber}'}),
      ChampionshipPhase.groups => (
          key: LocaleKeys.admin_championship_rounds_group_matchday,
          args: {'group': groupLetter(round.groupNumber ?? 0), 'round': '${round.roundNumber}'},
        ),
      ChampionshipPhase.swiss => (key: LocaleKeys.admin_championship_rounds_swiss_round, args: {'round': '${round.roundNumber}'}),
      _ => (key: LocaleKeys.admin_championship_rounds_round, args: {'round': '${round.roundNumber}'}),
    };

/// Las rondas que se leen como jornadas (liga, grupos y suizo): las eliminatorias tienen su propia vista, la llave.
List<ChampionshipRoundModel> listMatchdayRounds(ChampionshipModel championship) =>
    championship.rounds.where((round) => !round.phase.isElimination).toList();

List<ChampionshipRoundModel> listDoubleEliminationRounds(ChampionshipModel championship) =>
    championship.rounds.where((round) => round.phase == ChampionshipPhase.doubleElimination).toList();

/// La ronda con que abrir: la primera que aún tiene un partido sin resultado (la próxima a jugar) o, si todo se jugó, la última.
int findCurrentRoundIndex(List<ChampionshipRoundModel> rounds) {
  final firstUnplayed = rounds.indexWhere((round) => round.ties.any((tie) => tie.legs.any((leg) => !leg.hasResult)));
  if (firstUnplayed >= 0) return firstUnplayed;
  return rounds.isEmpty ? 0 : rounds.length - 1;
}

// ---------------------------------------------------------------- llave

/// «Final», «Semifinales», «Cuartos de final», «Octavos de final» y, más atrás, «Ronda de 32», «Ronda de 64»…
/// [roundsFromEnd] es 0 para la final.
AdminText describeKnockoutRound(int roundsFromEnd) => switch (roundsFromEnd) {
      0 => plainText(LocaleKeys.admin_championship_bracket_final),
      1 => plainText(LocaleKeys.admin_championship_bracket_semifinals),
      2 => plainText(LocaleKeys.admin_championship_bracket_quarterfinals),
      3 => plainText(LocaleKeys.admin_championship_bracket_round_of_16),
      _ => (key: LocaleKeys.admin_championship_bracket_round_of, args: {'teams': '${1 << (roundsFromEnd + 1)}'}),
    };

/// La llave: una columna por ronda, de la primera a la final, con las rondas aún no generadas incluidas (salen vacías, para
/// que se vea el camino hasta la final).
List<KnockoutColumn> buildKnockoutColumns(ChampionshipModel championship) {
  final generated = championship.rounds.where((round) => round.phase == ChampionshipPhase.knockout).toList();
  final totalRounds = _countKnockoutRounds(championship, generated);
  return [
    for (var roundNumber = 1; roundNumber <= totalRounds; roundNumber++)
      _buildColumn(roundNumber, totalRounds, generated.where((round) => round.roundNumber == roundNumber).firstOrNull),
  ];
}

KnockoutColumn _buildColumn(int roundNumber, int totalRounds, ChampionshipRoundModel? round) {
  return KnockoutColumn(
    roundNumber: roundNumber,
    label: describeKnockoutRound(totalRounds - roundNumber),
    expectedTies: 1 << (totalRounds - roundNumber),
    ties: round?.ties.where((tie) => tie.stage == MatchStage.knockout).toList() ?? const [],
    thirdPlace: round?.ties.where((tie) => tie.stage == MatchStage.thirdPlace).firstOrNull,
  );
}

/// Cuántas rondas tiene la eliminatoria: las que pide el número de equipos que llegan o, si no se sabe, las ya generadas.
int _countKnockoutRounds(ChampionshipModel championship, List<ChampionshipRoundModel> generated) {
  final teamCount = championship.knockoutTeamCount;
  if (teamCount != null && teamCount >= 2) return _roundsNeededFor(teamCount);
  return generated.fold<int>(0, (highest, round) => round.roundNumber > highest ? round.roundNumber : highest);
}

/// Rondas para eliminar hasta un campeón: el menor `n` con `2^n >= equipos`.
int _roundsNeededFor(int teamCount) {
  var rounds = 0;
  var capacity = 1;
  while (capacity < teamCount) {
    capacity *= 2;
    rounds++;
  }
  return rounds;
}

// ---------------------------------------------------------------- siguiente paso

/// Qué dice y qué ofrece la tarjeta del siguiente paso. Sin el calendario configurado nada se puede generar, y eso es lo que
/// dice en vez de «todo listo».
NextStepView describeNextStep(ChampionshipModel championship) {
  final step = championship.nextStep;
  if (step == null || step.action == null) return NextStepView(tone: StatusTone.mute, message: plainText(LocaleKeys.admin_championship_next_no_format));
  final canRun = championship.scheduleConfigured;
  final calendarRequired = plainText(LocaleKeys.admin_championship_next_calendar_required);
  final round = '${step.roundNumber ?? 1}';
  return switch (step.action!) {
    ChampionshipAction.noFormat => NextStepView(tone: StatusTone.warn, message: plainText(LocaleKeys.admin_championship_next_no_format)),
    ChampionshipAction.notEnoughTeams => NextStepView(tone: StatusTone.warn, message: _notEnoughTeamsMessage(step)),
    ChampionshipAction.generateCalendar => _generateCalendarStep(step, canRun, calendarRequired),
    ChampionshipAction.generateRound => NextStepView(
        tone: StatusTone.info,
        message: canRun ? (key: LocaleKeys.admin_championship_next_generate_round, args: {'round': round}) : calendarRequired,
        runLabel: (key: LocaleKeys.admin_championship_actions_generate_round, args: {'round': round}),
        canRun: canRun,
        needsCalendarSetup: !canRun,
      ),
    ChampionshipAction.waitingResults => NextStepView(
        tone: StatusTone.warn,
        message: (key: LocaleKeys.admin_championship_next_waiting_results, args: {'count': '${step.pendingMatches}'}),
      ),
    ChampionshipAction.needsTiebreak => NextStepView(
        tone: StatusTone.warn,
        message: (key: LocaleKeys.admin_championship_next_needs_tiebreak, args: {'count': '${step.matchesToResolve.length}'}),
      ),
    ChampionshipAction.finished => NextStepView(tone: StatusTone.ok, message: plainText(LocaleKeys.admin_championship_next_finished)),
  };
}

NextStepView _generateCalendarStep(NextStepModel step, bool canRun, AdminText calendarRequired) {
  final isGroupStage = step.phase == ChampionshipPhase.groups;
  return NextStepView(
    tone: StatusTone.info,
    message: canRun
        ? plainText(isGroupStage ? LocaleKeys.admin_championship_next_generate_calendar_groups : LocaleKeys.admin_championship_next_generate_calendar_league)
        : calendarRequired,
    runLabel: plainText(isGroupStage ? LocaleKeys.admin_championship_actions_generate_groups_calendar : LocaleKeys.admin_championship_actions_generate_league_calendar),
    canRun: canRun,
    needsCalendarSetup: !canRun,
  );
}

/// Pocos equipos o, en el sistema suizo, equipos suficientes pero en número impar.
AdminText _notEnoughTeamsMessage(NextStepModel step) {
  if (step.evenTeamsRequired && step.registeredTeams >= step.requiredTeams) {
    return (key: LocaleKeys.admin_championship_next_needs_even_teams, args: {'registered': '${step.registeredTeams}'});
  }
  return (
    key: LocaleKeys.admin_championship_next_not_enough_teams,
    args: {'required': '${step.requiredTeams}', 'registered': '${step.registeredTeams}'},
  );
}
