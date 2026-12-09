import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/shared/enums/category_eligibility_issue.dart';

/// Los motivos con que el backend rechaza una petición de un equipo (`TeamError`): el texto es nuestro, el código es suyo.
enum TeamErrorCode {
  nameAlreadyExists('NAME_ALREADY_EXISTS', LocaleKeys.admin_teams_errors_name_exists),
  categoryNotFound('CATEGORY_NOT_FOUND', LocaleKeys.admin_teams_errors_category_not_found),
  invalidStatus('INVALID_STATUS', LocaleKeys.admin_teams_errors_invalid_status),

  /// No es de un campo: todo el equipo está apagado y no recibe invitaciones, código ni jugadores.
  teamInactive('TEAM_INACTIVE', LocaleKeys.admin_teams_errors_team_inactive);

  const TeamErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}

/// El texto con que se explica por qué una persona no puede jugar en la categoría de un equipo (voz del administrador). Un
/// motivo desconocido, o ninguno, da el genérico.
String eligibilityKeyOf(CategoryEligibilityIssue? issue) => switch (issue) {
      CategoryEligibilityIssue.genderNotAllowed => LocaleKeys.admin_teams_eligibility_gender_not_allowed,
      CategoryEligibilityIssue.genderRequired => LocaleKeys.admin_teams_eligibility_gender_required,
      CategoryEligibilityIssue.birthDateRequired => LocaleKeys.admin_teams_eligibility_birth_date_required,
      CategoryEligibilityIssue.tooYoung => LocaleKeys.admin_teams_eligibility_too_young,
      CategoryEligibilityIssue.tooOld => LocaleKeys.admin_teams_eligibility_too_old,
      null => LocaleKeys.admin_teams_eligibility_unknown,
    };

/// La clave del texto que explica un rechazo del backend: uno de los códigos de un equipo o los cinco de la categoría (una
/// invitación a quien la categoría nunca admitirá). Null si el backend dijo otra cosa: la pantalla usa su mensaje genérico.
String? teamErrorKeyOf(AdminFailure failure) {
  final code = failure.firstOf(TeamErrorCode.values, (code) => code.apiCode);
  if (code != null) return code.translationKey;
  final issue = failure.firstOf(CategoryEligibilityIssue.values, (issue) => issue.code);
  return issue == null ? null : eligibilityKeyOf(issue);
}
