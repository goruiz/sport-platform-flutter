import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// El estado de un partido (`MatchStatus` del backend), con el texto con que se lee y el tono con que se pinta (nunca solo el color: siempre con su nombre).
///
/// Un estado que esta versión de la app no conoce es [unknown]: se enseña como «Estado desconocido» y no se confunde
/// con «Programado», que además es lo que haría creer que el partido sigue en pie.
enum MatchStatus {
  scheduled('SCHEDULED', LocaleKeys.leagues_match_status_scheduled, StatusTone.info),
  inProgress('IN_PROGRESS', LocaleKeys.leagues_match_status_in_progress, StatusTone.live),
  finished('FINISHED', LocaleKeys.leagues_match_status_finished, StatusTone.mute),
  cancelled('CANCELLED', LocaleKeys.leagues_match_status_cancelled, StatusTone.mute),
  postponed('POSTPONED', LocaleKeys.leagues_match_status_postponed, StatusTone.warn),
  suspended('SUSPENDED', LocaleKeys.leagues_match_status_suspended, StatusTone.warn),
  rescheduled('RESCHEDULED', LocaleKeys.leagues_match_status_rescheduled, StatusTone.info),
  completed('COMPLETED', LocaleKeys.leagues_match_status_finished, StatusTone.mute),
  unknown(null, LocaleKeys.leagues_match_status_unknown, StatusTone.mute);

  const MatchStatus(this.apiValue, this.label, this.tone);

  /// El texto con que el backend lo manda; null en [unknown], que es todo lo que no se reconoce.
  final String? apiValue;

  /// La clave de traducción del nombre del estado.
  final String label;

  final StatusTone tone;

  static MatchStatus fromApi(String? value) {
    final normalized = value?.toUpperCase();
    for (final status in values) {
      if (status.apiValue != null && status.apiValue == normalized) return status;
    }
    return MatchStatus.unknown;
  }
}
