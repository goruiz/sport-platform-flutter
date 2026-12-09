import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/settings/domain/setting_key.dart';

/// Si la plataforma hace algo con una regla o solo se lo cuenta a los equipos. La pantalla lo dice en cada una.
enum SettingEffect {
  /// El backend la aplica: rechaza lo que la rompe o ajusta el calendario (las seis reglas, desde el 2026-11-10).
  enforced(LocaleKeys.admin_settings_effect_enforced, LocaleKeys.admin_settings_effect_enforced_hint, StatusTone.ok),

  /// Se guarda y se envía a las apps; no cambia el calendario ni rechaza nada. Hoy ninguna regla es así.
  informative(LocaleKeys.admin_settings_effect_informative, LocaleKeys.admin_settings_effect_informative_hint, StatusTone.mute);

  const SettingEffect(this.labelKey, this.hintKey, this.tone);

  final String labelKey;
  final String hintKey;
  final StatusTone tone;
}

enum SettingControl { number, toggle }

/// Los grupos en que se muestran las reglas, en el orden en que aparecen.
enum SettingSection {
  matches(LocaleKeys.admin_settings_sections_matches),
  results(LocaleKeys.admin_settings_sections_results),
  disputes(LocaleKeys.admin_settings_sections_disputes);

  const SettingSection(this.titleKey);

  final String titleKey;
}

/// Lo que puede valer un número. Repite `app.settings.*` del backend, que rechaza todo lo que quede fuera: si uno cambia,
/// cambia el otro.
class NumberLimits {
  final int min;
  final int max;

  const NumberLimits(this.min, this.max);
}

class SettingsLimits {
  SettingsLimits._();

  static const matchWaitMinutes = NumberLimits(0, 60);
  static const maxSubstitutions = NumberLimits(0, 20);
  static const extraTimeMinutes = NumberLimits(0, 60);
  static const disputeWindowHours = NumberLimits(1, 720);
}

/// Una regla con todo lo que la pantalla necesita para dibujarla: es la única tabla de datos, así que agregar una regla es
/// agregar una fila aquí (y su campo en la respuesta del backend).
class SettingRule {
  final SettingKey key;
  final SettingSection section;
  final SettingControl control;
  final SettingEffect effect;
  final String labelKey;
  final String hintKey;

  /// La unidad junto a un número («min», «h»); null en un interruptor.
  final String? unitKey;

  /// Lo que puede valer un número; null en un interruptor.
  final NumberLimits? limits;

  const SettingRule({
    required this.key,
    required this.section,
    required this.control,
    required this.effect,
    required this.labelKey,
    required this.hintKey,
    this.unitKey,
    this.limits,
  });
}

/// Las reglas en el orden en que se muestran.
const List<SettingRule> settingRules = [
  SettingRule(
    key: SettingKey.matchWaitMinutes,
    section: SettingSection.matches,
    control: SettingControl.number,
    effect: SettingEffect.enforced,
    labelKey: LocaleKeys.admin_settings_rules_match_wait_minutes_label,
    hintKey: LocaleKeys.admin_settings_rules_match_wait_minutes_hint,
    unitKey: LocaleKeys.admin_settings_units_minutes,
    limits: SettingsLimits.matchWaitMinutes,
  ),
  SettingRule(
    key: SettingKey.maxSubstitutions,
    section: SettingSection.matches,
    control: SettingControl.number,
    effect: SettingEffect.enforced,
    labelKey: LocaleKeys.admin_settings_rules_max_substitutions_label,
    hintKey: LocaleKeys.admin_settings_rules_max_substitutions_hint,
    unitKey: LocaleKeys.admin_settings_units_substitutions,
    limits: SettingsLimits.maxSubstitutions,
  ),
  SettingRule(
    key: SettingKey.drawsAllowed,
    section: SettingSection.results,
    control: SettingControl.toggle,
    effect: SettingEffect.enforced,
    labelKey: LocaleKeys.admin_settings_rules_draws_allowed_label,
    hintKey: LocaleKeys.admin_settings_rules_draws_allowed_hint,
  ),
  SettingRule(
    key: SettingKey.penaltiesEnabled,
    section: SettingSection.results,
    control: SettingControl.toggle,
    effect: SettingEffect.enforced,
    labelKey: LocaleKeys.admin_settings_rules_penalties_enabled_label,
    hintKey: LocaleKeys.admin_settings_rules_penalties_enabled_hint,
  ),
  SettingRule(
    key: SettingKey.extraTimeMinutes,
    section: SettingSection.results,
    control: SettingControl.number,
    effect: SettingEffect.enforced,
    labelKey: LocaleKeys.admin_settings_rules_extra_time_minutes_label,
    hintKey: LocaleKeys.admin_settings_rules_extra_time_minutes_hint,
    unitKey: LocaleKeys.admin_settings_units_minutes,
    limits: SettingsLimits.extraTimeMinutes,
  ),
  SettingRule(
    key: SettingKey.disputeWindowHours,
    section: SettingSection.disputes,
    control: SettingControl.number,
    effect: SettingEffect.enforced,
    labelKey: LocaleKeys.admin_settings_rules_dispute_window_hours_label,
    hintKey: LocaleKeys.admin_settings_rules_dispute_window_hours_hint,
    unitKey: LocaleKeys.admin_settings_units_hours,
    limits: SettingsLimits.disputeWindowHours,
  ),
];

/// Las reglas de un grupo, en el orden en que se muestran.
List<SettingRule> rulesOfSection(SettingSection section) => settingRules.where((rule) => rule.section == section).toList();

/// Los grupos que tienen al menos una regla, para no dibujar nunca un título vacío.
List<SettingSection> sectionsWithRules() => SettingSection.values.where((section) => rulesOfSection(section).isNotEmpty).toList();
