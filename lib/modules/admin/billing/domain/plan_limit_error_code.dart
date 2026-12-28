import 'package:de_rebote/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza algo porque el plan no tiene lugar para lo que se crea o no incluye lo que se usa
/// (`BillingError`): llegan como el `message` de un 400. Los ven varias pantallas (equipos, eventos, equipos de un evento,
/// complejos y administradores), por eso viven aquí y no en cada una.
enum PlanLimitErrorCode {
  eventLimitReached('PLAN_EVENT_LIMIT_REACHED', LocaleKeys.admin_billing_plan_limit_events),
  teamLimitReached('PLAN_TEAM_LIMIT_REACHED', LocaleKeys.admin_billing_plan_limit_teams),
  totalTeamsReached('PLAN_TOTAL_TEAMS_REACHED', LocaleKeys.admin_billing_plan_limit_total_teams),
  complexLimitReached('PLAN_COMPLEX_LIMIT_REACHED', LocaleKeys.admin_billing_plan_limit_complexes),
  adminLimitReached('PLAN_ADMIN_LIMIT_REACHED', LocaleKeys.admin_billing_plan_limit_administrators),
  formatNotIncluded('PLAN_FORMAT_NOT_INCLUDED', LocaleKeys.admin_billing_plan_limit_format),
  exportNotIncluded('PLAN_EXPORT_NOT_INCLUDED', LocaleKeys.admin_billing_plan_limit_export);

  const PlanLimitErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}

/// Los motivos con que el backend rechaza tocar algo que el plan de la organización ya no cubre (`PlanLockError`): la cuenta
/// es de solo lectura, el evento o complejo está bloqueado, o el evento tiene más equipos de los que el plan permite. Llegan
/// como el `message` de un 403 (el último, de un 400).
enum PlanLockErrorCode {
  adminLocked('PLAN_ADMIN_LOCKED', LocaleKeys.admin_billing_plan_lock_errors_admin_locked),
  itemLocked('PLAN_ITEM_LOCKED', LocaleKeys.admin_billing_plan_lock_errors_item_locked),
  teamsOverLimit('PLAN_TEAMS_OVER_LIMIT', LocaleKeys.admin_billing_plan_lock_errors_teams_over_limit);

  const PlanLockErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}

/// La clave del texto de un código de límite o de bloqueo del plan; null si [rawCode] es cualquier otro mensaje.
String? findPlanLimitErrorKey(String? rawCode) {
  if (rawCode == null) return null;
  for (final code in PlanLimitErrorCode.values) {
    if (code.apiCode == rawCode) return code.translationKey;
  }
  for (final code in PlanLockErrorCode.values) {
    if (code.apiCode == rawCode) return code.translationKey;
  }
  return null;
}
