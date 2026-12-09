import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// A qué se puede acotar la lista de descansos.
enum HolidayScope {
  all(LocaleKeys.admin_holidays_filters_all),
  upcoming(LocaleKeys.admin_holidays_filters_upcoming),
  past(LocaleKeys.admin_holidays_filters_past),
  recurring(LocaleKeys.admin_holidays_filters_recurring);

  const HolidayScope(this.translationKey);

  final String translationKey;
}
