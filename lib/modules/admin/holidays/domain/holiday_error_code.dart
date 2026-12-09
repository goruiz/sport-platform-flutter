import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza un descanso (`HolidayError`): el texto es nuestro, el código es suyo.
enum HolidayErrorCode {
  dateAlreadyExists('DATE_ALREADY_EXISTS', LocaleKeys.admin_holidays_errors_date_exists),
  endDateBeforeDate('END_DATE_BEFORE_DATE', LocaleKeys.admin_holidays_errors_end_before_start),
  rangeTooLong('RANGE_TOO_LONG', LocaleKeys.admin_holidays_errors_range_too_long);

  const HolidayErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;

  /// Null si [code] no es uno que conozcamos (un texto libre del backend).
  static HolidayErrorCode? fromApi(String code) {
    for (final known in values) {
      if (known.apiCode == code) return known;
    }
    return null;
  }
}
