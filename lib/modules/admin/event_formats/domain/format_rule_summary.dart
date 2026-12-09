import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_rule.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_rules.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_structure.dart';

/// Un texto traducido con sus argumentos: la clave y lo que rellena sus `{}`. Lo arma la lógica pura y lo traduce la pantalla.
class RuleText {
  final String key;
  final Map<String, String> args;

  const RuleText(this.key, [this.args = const {}]);
}

/// Una línea de la lista: uno o más textos que se leen seguidos («Ida y vuelta · Victoria 3 · Empate 1 · Derrota 0»).
class RuleLine {
  final List<RuleText> parts;

  const RuleLine(this.parts);
}

/// Lo que se muestra cuando un número que el formato debería tener falta (no se espera del backend).
const String _missingValueText = '—';

/// Una línea corta por cada parte del formato (grupos, rondas suizas, tabla de puntos, playoffs, eliminatorias), para la lista.
/// Vacía para un formato sin reglas (anterior a que existieran).
List<RuleLine> describeFormatRules(FormatStructure? structure, FormatRules rules) {
  bool uses(FormatRule rule) => isRuleApplicable(structure, rule);
  return [
    if (uses(FormatRule.groupCount)) _describeGroups(rules),
    if (uses(FormatRule.swissRounds))
      RuleLine([RuleText(LocaleKeys.admin_event_formats_summary_swiss_rounds, {'count': _show(rules.swissRounds)})]),
    if (uses(FormatRule.pointsForWin)) _describePointsTable(rules),
    if (uses(FormatRule.playoffTeams))
      RuleLine([RuleText(LocaleKeys.admin_event_formats_summary_playoff_teams, {'count': _show(rules.playoffTeams)})]),
    if (uses(FormatRule.knockoutRoundTrip)) _describeKnockout(rules),
  ];
}

String _show(int? value) => value?.toString() ?? _missingValueText;

RuleLine _describeGroups(FormatRules rules) => RuleLine([
      RuleText(
        LocaleKeys.admin_event_formats_summary_groups,
        {'count': _show(rules.groupCount), 'advancing': _show(rules.teamsAdvancingPerGroup)},
      ),
    ]);

/// La ida y vuelta (si la estructura la tiene) y los puntos. Las rondas suizas nunca repiten un cruce, así que no tienen ida
/// y vuelta que describir: solo los puntos.
RuleLine _describePointsTable(FormatRules rules) {
  final roundTrip = rules.roundTrip;
  return RuleLine([
    if (roundTrip != null)
      RuleText(roundTrip ? LocaleKeys.admin_event_formats_summary_round_trip : LocaleKeys.admin_event_formats_summary_single_leg),
    RuleText(
      LocaleKeys.admin_event_formats_summary_points,
      {'win': _show(rules.pointsForWin), 'draw': _show(rules.pointsForDraw), 'loss': _show(rules.pointsForLoss)},
    ),
  ]);
}

/// Cómo se juega cada cruce y, si los hay, el tercer puesto y la revancha de la final.
RuleLine _describeKnockout(FormatRules rules) => RuleLine([
      RuleText(
        rules.knockoutRoundTrip == true
            ? LocaleKeys.admin_event_formats_summary_knockout_round_trip
            : LocaleKeys.admin_event_formats_summary_knockout_single_leg,
      ),
      if (rules.thirdPlaceMatch == true) const RuleText(LocaleKeys.admin_event_formats_summary_third_place),
      if (rules.grandFinalReset == true) const RuleText(LocaleKeys.admin_event_formats_summary_grand_final_reset),
    ]);
