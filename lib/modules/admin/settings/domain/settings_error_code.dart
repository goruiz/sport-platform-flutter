import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza la configuración (`SettingsError`): el texto es nuestro, el código es suyo.
enum SettingsErrorCode {
  outOfRange('OUT_OF_RANGE', LocaleKeys.admin_settings_validation_out_of_range);

  const SettingsErrorCode(this.apiCode, this.reasonKey);

  final String apiCode;

  /// El motivo redactado para seguir a la etiqueta de su campo («Cambios por equipo está fuera del rango permitido»).
  final String reasonKey;

  static SettingsErrorCode? fromApi(String code) {
    for (final value in values) {
      if (value.apiCode == code) return value;
    }
    return null;
  }
}
