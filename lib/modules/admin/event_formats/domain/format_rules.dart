import 'package:sport_platform/modules/admin/event_formats/domain/format_rule.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_structure.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/tiebreaker_criterion.dart';

/// Las reglas de un formato tal como las guarda el backend: las que su estructura no usa están en `null` (también todas las de
/// un formato anterior a las reglas).
class FormatRules {
  /// Partidos de ida y vuelta en la liga (o en cada grupo).
  final bool? roundTrip;
  final int? pointsForWin;
  final int? pointsForDraw;
  final int? pointsForLoss;

  /// En orden de prioridad; vacía = los empates en puntos no se desempatan.
  final List<TiebreakerCriterion>? tiebreakers;
  final int? swissRounds;
  final int? groupCount;
  final int? teamsAdvancingPerGroup;

  /// Equipos que pasan de la liga (o de las rondas suizas) a las eliminatorias.
  final int? playoffTeams;

  /// Ida y vuelta en cada cruce de eliminatoria.
  final bool? knockoutRoundTrip;
  final bool? thirdPlaceMatch;

  /// Doble eliminación: quien llega por la llave de perdedores y gana la final obliga a jugar una segunda.
  final bool? grandFinalReset;

  const FormatRules({
    this.roundTrip,
    this.pointsForWin,
    this.pointsForDraw,
    this.pointsForLoss,
    this.tiebreakers,
    this.swissRounds,
    this.groupCount,
    this.teamsAdvancingPerGroup,
    this.playoffTeams,
    this.knockoutRoundTrip,
    this.thirdPlaceMatch,
    this.grandFinalReset,
  });

  static const none = FormatRules();

  /// Los campos tal como viajan en una petición, con `null` en lo que no se usa (el backend lo borra por su cuenta).
  Map<String, dynamic> toJson() => {
        FormatRule.roundTrip.apiField: roundTrip,
        FormatRule.pointsForWin.apiField: pointsForWin,
        FormatRule.pointsForDraw.apiField: pointsForDraw,
        FormatRule.pointsForLoss.apiField: pointsForLoss,
        FormatRule.tiebreakers.apiField: tiebreakers?.map((criterion) => criterion.apiValue).toList(),
        FormatRule.swissRounds.apiField: swissRounds,
        FormatRule.groupCount.apiField: groupCount,
        FormatRule.teamsAdvancingPerGroup.apiField: teamsAdvancingPerGroup,
        FormatRule.playoffTeams.apiField: playoffTeams,
        FormatRule.knockoutRoundTrip.apiField: knockoutRoundTrip,
        FormatRule.thirdPlaceMatch.apiField: thirdPlaceMatch,
        FormatRule.grandFinalReset.apiField: grandFinalReset,
      };
}

/// Todas las reglas con valor: lo que guarda el formulario, porque una regla que la estructura no usa solo se oculta ahí (y
/// conserva su valor por si la persona cambia de idea).
class CompleteFormatRules {
  final bool roundTrip;
  final int pointsForWin;
  final int pointsForDraw;
  final int pointsForLoss;
  final List<TiebreakerCriterion> tiebreakers;
  final int swissRounds;
  final int groupCount;
  final int teamsAdvancingPerGroup;
  final int playoffTeams;
  final bool knockoutRoundTrip;
  final bool thirdPlaceMatch;
  final bool grandFinalReset;

  const CompleteFormatRules({
    required this.roundTrip,
    required this.pointsForWin,
    required this.pointsForDraw,
    required this.pointsForLoss,
    required this.tiebreakers,
    required this.swissRounds,
    required this.groupCount,
    required this.teamsAdvancingPerGroup,
    required this.playoffTeams,
    required this.knockoutRoundTrip,
    required this.thirdPlaceMatch,
    required this.grandFinalReset,
  });

  /// Lo que toma una regla que el formato aún no tiene (un formato nuevo, o un cambio a una estructura que la necesita).
  static const defaults = CompleteFormatRules(
    roundTrip: false,
    pointsForWin: 3,
    pointsForDraw: 1,
    pointsForLoss: 0,
    tiebreakers: TiebreakerCriterion.defaults,
    swissRounds: 5,
    groupCount: 4,
    teamsAdvancingPerGroup: 2,
    playoffTeams: 4,
    knockoutRoundTrip: false,
    thirdPlaceMatch: false,
    grandFinalReset: false,
  );

  /// Arma las reglas con lo que guarda el formulario: los números y los interruptores por regla, y los desempates en orden.
  factory CompleteFormatRules.fromValues({
    required Map<FormatRule, int> numbers,
    required Map<FormatRule, bool> flags,
    required List<TiebreakerCriterion> tiebreakers,
  }) =>
      CompleteFormatRules(
        roundTrip: flags[FormatRule.roundTrip]!,
        pointsForWin: numbers[FormatRule.pointsForWin]!,
        pointsForDraw: numbers[FormatRule.pointsForDraw]!,
        pointsForLoss: numbers[FormatRule.pointsForLoss]!,
        tiebreakers: tiebreakers,
        swissRounds: numbers[FormatRule.swissRounds]!,
        groupCount: numbers[FormatRule.groupCount]!,
        teamsAdvancingPerGroup: numbers[FormatRule.teamsAdvancingPerGroup]!,
        playoffTeams: numbers[FormatRule.playoffTeams]!,
        knockoutRoundTrip: flags[FormatRule.knockoutRoundTrip]!,
        thirdPlaceMatch: flags[FormatRule.thirdPlaceMatch]!,
        grandFinalReset: flags[FormatRule.grandFinalReset]!,
      );

  /// El valor de cada regla que es un número, por regla.
  Map<FormatRule, int> get numbers => {
        FormatRule.pointsForWin: pointsForWin,
        FormatRule.pointsForDraw: pointsForDraw,
        FormatRule.pointsForLoss: pointsForLoss,
        FormatRule.swissRounds: swissRounds,
        FormatRule.groupCount: groupCount,
        FormatRule.teamsAdvancingPerGroup: teamsAdvancingPerGroup,
        FormatRule.playoffTeams: playoffTeams,
      };

  /// El valor de cada regla que es un sí o un no, por regla.
  Map<FormatRule, bool> get flags => {
        FormatRule.roundTrip: roundTrip,
        FormatRule.knockoutRoundTrip: knockoutRoundTrip,
        FormatRule.thirdPlaceMatch: thirdPlaceMatch,
        FormatRule.grandFinalReset: grandFinalReset,
      };

  /// Una regla sin valor (null) toma el que trae por defecto, para que cambiar de estructura enseñe valores razonables.
  factory CompleteFormatRules.fillMissing(FormatRules rules) => CompleteFormatRules(
        roundTrip: rules.roundTrip ?? defaults.roundTrip,
        pointsForWin: rules.pointsForWin ?? defaults.pointsForWin,
        pointsForDraw: rules.pointsForDraw ?? defaults.pointsForDraw,
        pointsForLoss: rules.pointsForLoss ?? defaults.pointsForLoss,
        tiebreakers: [...(rules.tiebreakers ?? defaults.tiebreakers)],
        swissRounds: rules.swissRounds ?? defaults.swissRounds,
        groupCount: rules.groupCount ?? defaults.groupCount,
        teamsAdvancingPerGroup: rules.teamsAdvancingPerGroup ?? defaults.teamsAdvancingPerGroup,
        playoffTeams: rules.playoffTeams ?? defaults.playoffTeams,
        knockoutRoundTrip: rules.knockoutRoundTrip ?? defaults.knockoutRoundTrip,
        thirdPlaceMatch: rules.thirdPlaceMatch ?? defaults.thirdPlaceMatch,
        grandFinalReset: rules.grandFinalReset ?? defaults.grandFinalReset,
      );

  /// Las reglas que la estructura usa conservan su valor; las demás pasan a `null`, que es lo que el backend guarda para ellas.
  FormatRules pickUsedBy(FormatStructure structure) {
    T? ifUsed<T>(FormatRule rule, T value) => isRuleApplicable(structure, rule) ? value : null;
    return FormatRules(
      roundTrip: ifUsed(FormatRule.roundTrip, roundTrip),
      pointsForWin: ifUsed(FormatRule.pointsForWin, pointsForWin),
      pointsForDraw: ifUsed(FormatRule.pointsForDraw, pointsForDraw),
      pointsForLoss: ifUsed(FormatRule.pointsForLoss, pointsForLoss),
      tiebreakers: ifUsed(FormatRule.tiebreakers, tiebreakers),
      swissRounds: ifUsed(FormatRule.swissRounds, swissRounds),
      groupCount: ifUsed(FormatRule.groupCount, groupCount),
      teamsAdvancingPerGroup: ifUsed(FormatRule.teamsAdvancingPerGroup, teamsAdvancingPerGroup),
      playoffTeams: ifUsed(FormatRule.playoffTeams, playoffTeams),
      knockoutRoundTrip: ifUsed(FormatRule.knockoutRoundTrip, knockoutRoundTrip),
      thirdPlaceMatch: ifUsed(FormatRule.thirdPlaceMatch, thirdPlaceMatch),
      grandFinalReset: ifUsed(FormatRule.grandFinalReset, grandFinalReset),
    );
  }
}
