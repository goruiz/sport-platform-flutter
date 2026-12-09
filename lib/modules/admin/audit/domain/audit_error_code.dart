import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza una consulta de la auditoría (`AuditError`): el texto es nuestro, el código es suyo.
enum AuditErrorCode {
  invalidEntityType('INVALID_ENTITY_TYPE', LocaleKeys.admin_audit_errors_invalid_entity_type),
  invalidAction('INVALID_ACTION', LocaleKeys.admin_audit_errors_invalid_action),
  invalidDate('INVALID_DATE', LocaleKeys.admin_audit_errors_invalid_date),
  dateRangeInverted('DATE_RANGE_INVERTED', LocaleKeys.admin_audit_errors_date_range_inverted),
  invalidOrganization('INVALID_ORGANIZATION', LocaleKeys.admin_audit_errors_invalid_organization);

  const AuditErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}
