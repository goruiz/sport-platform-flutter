import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// El aviso que sigue al organizador en toda pantalla de gestión, del más urgente al menos.
enum PlanNoticeKind {
  /// La cuenta del administrador está fuera del plan: solo puede leer.
  accountLocked(
    LocaleKeys.admin_billing_plan_lock_notice_account_locked_title,
    LocaleKeys.admin_billing_plan_lock_notice_account_locked_text,
    StatusTone.live,
  ),

  /// Hay elementos de la organización fuera del plan: bloqueados hasta que el plan los cubra o se borren.
  itemsLocked(
    LocaleKeys.admin_billing_plan_lock_notice_items_locked_title,
    LocaleKeys.admin_billing_plan_lock_notice_items_locked_text,
    StatusTone.warn,
  ),

  /// El plan terminó y solo lo sostienen los días de gracia.
  grace(
    LocaleKeys.admin_billing_plan_lock_notice_grace_title,
    LocaleKeys.admin_billing_plan_lock_notice_grace_text,
    StatusTone.warn,
  );

  const PlanNoticeKind(this.titleKey, this.textKey, this.tone);

  final String titleKey;

  /// El texto lleva `{count}` (los elementos bloqueados) y `{date}` (el fin de la gracia) donde le tocan.
  final String textKey;
  final StatusTone tone;
}

/// El único aviso que toca mostrar, o null cuando el plan cubre todo lo que la organización tiene.
PlanNoticeKind? pickPlanNotice({required bool isCallerLocked, required int lockedItemsCount, required bool isInGrace}) {
  if (isCallerLocked) return PlanNoticeKind.accountLocked;
  if (lockedItemsCount > 0) return PlanNoticeKind.itemsLocked;
  return isInGrace ? PlanNoticeKind.grace : null;
}
