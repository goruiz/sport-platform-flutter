import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Cómo se juega un evento (`EventFormatStructure` del backend). Decide qué reglas tiene un formato. Se declaran en el orden en
/// que las ofrece el selector.
enum FormatStructure {
  roundRobin('ROUND_ROBIN', LocaleKeys.admin_event_formats_structures_round_robin, LocaleKeys.admin_event_formats_structure_hints_round_robin, StatusTone.ok),
  swiss('SWISS', LocaleKeys.admin_event_formats_structures_swiss, LocaleKeys.admin_event_formats_structure_hints_swiss, StatusTone.info),
  knockout('KNOCKOUT', LocaleKeys.admin_event_formats_structures_knockout, LocaleKeys.admin_event_formats_structure_hints_knockout, StatusTone.warn),
  doubleElimination(
    'DOUBLE_ELIMINATION',
    LocaleKeys.admin_event_formats_structures_double_elimination,
    LocaleKeys.admin_event_formats_structure_hints_double_elimination,
    StatusTone.live,
  ),
  groupsKnockout(
    'GROUPS_KNOCKOUT',
    LocaleKeys.admin_event_formats_structures_groups_knockout,
    LocaleKeys.admin_event_formats_structure_hints_groups_knockout,
    StatusTone.info,
  ),
  leagueKnockout(
    'LEAGUE_KNOCKOUT',
    LocaleKeys.admin_event_formats_structures_league_knockout,
    LocaleKeys.admin_event_formats_structure_hints_league_knockout,
    StatusTone.mute,
  ),
  swissKnockout(
    'SWISS_KNOCKOUT',
    LocaleKeys.admin_event_formats_structures_swiss_knockout,
    LocaleKeys.admin_event_formats_structure_hints_swiss_knockout,
    StatusTone.mute,
  );

  const FormatStructure(this.apiValue, this.nameKey, this.hintKey, this.tone);

  final String apiValue;
  final String nameKey;

  /// La explicación de una línea que se muestra bajo el selector, para que se sepa qué significa cada una.
  final String hintKey;

  /// El color de su insignia en la lista.
  final StatusTone tone;

  /// La estructura que la creación de un formato trae elegida: la forma más común de llevar un campeonato.
  static const FormatStructure initial = FormatStructure.roundRobin;

  /// Null si el valor es nulo (un formato anterior a las reglas) o desconocido (un backend más nuevo).
  static FormatStructure? fromApi(String? value) {
    for (final structure in values) {
      if (structure.apiValue == value) return structure;
    }
    return null;
  }
}
