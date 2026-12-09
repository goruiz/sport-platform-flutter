import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Un día de juego del calendario. El backend espera el nombre en inglés (`java.time.DayOfWeek`), por eso [apiValue]; el orden
/// de los valores es el de la semana.
enum WeekDay {
  monday('MONDAY', LocaleKeys.admin_schedule_week_days_monday),
  tuesday('TUESDAY', LocaleKeys.admin_schedule_week_days_tuesday),
  wednesday('WEDNESDAY', LocaleKeys.admin_schedule_week_days_wednesday),
  thursday('THURSDAY', LocaleKeys.admin_schedule_week_days_thursday),
  friday('FRIDAY', LocaleKeys.admin_schedule_week_days_friday),
  saturday('SATURDAY', LocaleKeys.admin_schedule_week_days_saturday),
  sunday('SUNDAY', LocaleKeys.admin_schedule_week_days_sunday);

  const WeekDay(this.apiValue, this.translationKey);

  final String apiValue;
  final String translationKey;
}
