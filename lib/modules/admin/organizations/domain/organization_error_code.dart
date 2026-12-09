import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza una organización (`OrganizationError`): el texto es nuestro, el código es suyo.
enum OrganizationErrorCode {
  nameAlreadyExists('NAME_ALREADY_EXISTS', LocaleKeys.admin_organizations_errors_name_exists),
  invalidStatus('INVALID_STATUS', LocaleKeys.admin_organizations_errors_invalid_status),
  inUse('IN_USE', LocaleKeys.admin_organizations_errors_in_use);

  const OrganizationErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;

  /// Null si [code] no es uno que conozcamos (un texto libre del backend).
  static OrganizationErrorCode? fromApi(String code) {
    for (final known in values) {
      if (known.apiCode == code) return known;
    }
    return null;
  }
}
