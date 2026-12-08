import 'package:sport_platform/core/constants/locale_keys.g.dart';

// Lo mínimo que se le pide a un correo antes de mandarlo: que no esté vacío y que parezca uno. Función pura: la usan el
// inicio de sesión, la recuperación de la contraseña y la invitación de jugadores. El backend es quien lo valida de verdad.

/// Por qué lo escrito no sirve como correo.
enum EmailIssue {
  empty,
  invalid;

  String get translationKey => switch (this) {
        EmailIssue.empty => LocaleKeys.login_email_required,
        EmailIssue.invalid => LocaleKeys.login_email_invalid,
      };
}

/// Qué le pasa al correo escrito; null si sirve. No recorta espacios: quien los acepta (un campo pegado) lo hace antes.
EmailIssue? emailIssueOf(String? value) {
  if (value == null || value.isEmpty) return EmailIssue.empty;
  if (!value.contains('@')) return EmailIssue.invalid;
  return null;
}
