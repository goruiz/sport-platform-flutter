import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza un formato (`EventFormatError`): el texto es nuestro, el código es suyo.
enum EventFormatErrorCode {
  nameAlreadyExists('NAME_ALREADY_EXISTS', LocaleKeys.admin_event_formats_errors_name_exists),
  inUse('IN_USE', LocaleKeys.admin_event_formats_errors_in_use),
  ruleRequired('RULE_REQUIRED', LocaleKeys.admin_event_formats_errors_rule_required),
  pointsOrderInvalid('POINTS_ORDER_INVALID', LocaleKeys.admin_event_formats_errors_points_order),
  tiebreakersDuplicated('TIEBREAKERS_DUPLICATED', LocaleKeys.admin_event_formats_errors_tiebreakers_duplicated);

  const EventFormatErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;

  /// Null si [code] no es uno que conozcamos (un texto libre del backend).
  static EventFormatErrorCode? fromApi(String code) {
    for (final known in values) {
      if (known.apiCode == code) return known;
    }
    return null;
  }
}
