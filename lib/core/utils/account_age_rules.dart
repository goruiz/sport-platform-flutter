import 'package:de_rebote/core/constants/app_constants.dart';

// Quién puede tener una cuenta según su edad. Las mismas dos edades las aplica el backend (`AccountAgePolicy`), que es
// quien decide; aquí se revisan para explicarlo junto al campo. Funciones puras.

/// Los años cumplidos que tiene hoy quien nació en [birthDate].
int ageOn(DateTime birthDate, {required DateTime today}) {
  final hasHadBirthday =
      today.month > birthDate.month || (today.month == birthDate.month && today.day >= birthDate.day);
  return today.year - birthDate.year - (hasHadBirthday ? 0 : 1);
}

bool isBelowMinimumAccountAge(DateTime birthDate, {required DateTime today}) =>
    ageOn(birthDate, today: today) < AppConstants.minAccountAgeYears.value;

/// Tiene edad para una cuenta, pero solo con la autorización de su representante.
bool needsGuardianConsent(DateTime birthDate, {required DateTime today}) =>
    !isBelowMinimumAccountAge(birthDate, today: today) &&
    ageOn(birthDate, today: today) < AppConstants.guardianConsentAgeYears.value;
