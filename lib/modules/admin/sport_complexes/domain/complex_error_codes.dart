import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza un complejo (`SportComplexError`): el texto es nuestro, el código es suyo.
enum ComplexErrorCode {
  nameAlreadyExists('NAME_ALREADY_EXISTS', LocaleKeys.admin_sport_complexes_errors_name_exists),
  coordinatesIncomplete('COORDINATES_INCOMPLETE', LocaleKeys.admin_sport_complexes_errors_coordinates_incomplete),
  inUse('IN_USE', LocaleKeys.admin_sport_complexes_errors_in_use);

  const ComplexErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}

/// Los motivos con que el backend rechaza una cancha (`CourtError`).
enum CourtErrorCode {
  nameAlreadyExists('NAME_ALREADY_EXISTS', LocaleKeys.admin_sport_complexes_errors_court_name_exists);

  const CourtErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}
