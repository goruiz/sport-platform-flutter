import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/settings/data/models/settings_values.dart';
import 'package:sport_platform/modules/admin/settings/domain/setting_key.dart';
import 'package:sport_platform/modules/admin/settings/domain/setting_rule.dart';

/// Lo que está mal en un número escrito, con el motivo redactado para seguir a la etiqueta de su campo.
enum SettingsFieldProblem {
  required(LocaleKeys.admin_settings_validation_required),
  notInteger(LocaleKeys.admin_settings_validation_integer),
  belowMin(LocaleKeys.admin_settings_validation_min_value),
  aboveMax(LocaleKeys.admin_settings_validation_max_value);

  const SettingsFieldProblem(this.reasonKey);

  final String reasonKey;
}

/// «Etiqueta motivo.»: el motivo sigue a la etiqueta de su campo («Cambios por equipo debe ser al menos 0.»), con el punto final
/// una sola vez aunque el motivo ya lo trajera.
String formatFieldError(String label, String reason) => '$label ${reason.replaceFirst(RegExp(r'\.$'), '')}.';

/// Lo que la persona tiene escrito en el formulario de reglas, antes de guardarlo. Los números se guardan como texto (lo que
/// hay en la casilla, aunque esté vacío o a medias) y por eso pueden ser inválidos; los interruptores siempre valen algo.
class SettingsDraft {
  final Map<SettingKey, String> _numbers;
  final Map<SettingKey, bool> _flags;

  const SettingsDraft._(this._numbers, this._flags);

  factory SettingsDraft.fromValues(SettingsValues values) => SettingsDraft._(
        {
          SettingKey.matchWaitMinutes: '${values.matchWaitMinutes}',
          SettingKey.maxSubstitutions: '${values.maxSubstitutions}',
          SettingKey.extraTimeMinutes: '${values.extraTimeMinutes}',
          SettingKey.disputeWindowHours: '${values.disputeWindowHours}',
        },
        {SettingKey.drawsAllowed: values.drawsAllowed, SettingKey.penaltiesEnabled: values.penaltiesEnabled},
      );

  String numberText(SettingKey key) => _numbers[key] ?? '';

  bool flag(SettingKey key) => _flags[key] ?? false;

  SettingsDraft withNumberText(SettingKey key, String text) => SettingsDraft._({..._numbers, key: text}, _flags);

  SettingsDraft withFlag(SettingKey key, bool value) => SettingsDraft._(_numbers, {..._flags, key: value});

  /// Qué está mal en el número de [key]; null si está bien (o si la regla no es un número).
  SettingsFieldProblem? problemOf(SettingKey key) {
    final limits = settingRules.firstWhere((rule) => rule.key == key).limits;
    final text = numberText(key).trim();
    if (limits == null) return null;
    if (text.isEmpty) return SettingsFieldProblem.required;
    final number = int.tryParse(text);
    if (number == null) return SettingsFieldProblem.notInteger;
    if (number < limits.min) return SettingsFieldProblem.belowMin;
    if (number > limits.max) return SettingsFieldProblem.aboveMax;
    return null;
  }

  bool get isValid => _numbers.keys.every((key) => problemOf(key) == null);

  /// Las reglas listas para enviar; null mientras algún número esté mal.
  SettingsValues? toValues() {
    if (!isValid) return null;
    int number(SettingKey key) => int.parse(numberText(key).trim());
    return SettingsValues(
      matchWaitMinutes: number(SettingKey.matchWaitMinutes),
      maxSubstitutions: number(SettingKey.maxSubstitutions),
      drawsAllowed: flag(SettingKey.drawsAllowed),
      extraTimeMinutes: number(SettingKey.extraTimeMinutes),
      penaltiesEnabled: flag(SettingKey.penaltiesEnabled),
      disputeWindowHours: number(SettingKey.disputeWindowHours),
    );
  }

  /// Hay algo sin guardar: lo escrito es distinto de lo guardado (un número a medias o vacío también lo es).
  bool differsFrom(SettingsValues saved) => toValues() != saved;
}
