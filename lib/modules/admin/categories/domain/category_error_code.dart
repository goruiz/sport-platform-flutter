import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza una categoría (`CategoryError`): el texto es nuestro, el código es suyo.
enum CategoryErrorCode {
  nameAlreadyExists('NAME_ALREADY_EXISTS', LocaleKeys.admin_categories_errors_name_exists),
  inUse('IN_USE', LocaleKeys.admin_categories_errors_in_use),
  invalidGender('INVALID_GENDER', LocaleKeys.admin_categories_errors_invalid_gender),
  ageOutOfRange('AGE_OUT_OF_RANGE', LocaleKeys.admin_categories_errors_age_out_of_range),
  ageRangeInverted('AGE_RANGE_INVERTED', LocaleKeys.admin_categories_errors_max_below_min);

  const CategoryErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}
