import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza algo de un evento o de sus inscripciones: el texto es nuestro, el código es suyo.
enum EventErrorCode {
  /// El campeonato del evento ya tiene partidos: el formato ya no se puede cambiar.
  formatLockedByChampionship('FORMAT_LOCKED_BY_CHAMPIONSHIP', LocaleKeys.admin_events_errors_format_locked),
  sportComplexNotFound('SPORT_COMPLEX_NOT_FOUND', LocaleKeys.admin_events_errors_sport_complex_not_found),

  /// Un equipo inactivo no se inscribe: hay que activarlo antes.
  teamInactive('TEAM_INACTIVE', LocaleKeys.admin_events_errors_team_inactive),

  /// Lo que una cuenta crea solo lo cambia ella o un administrador.
  notTheCreator('NOT_THE_CREATOR', LocaleKeys.admin_events_errors_not_the_creator);

  const EventErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}
