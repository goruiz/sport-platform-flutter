import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';

/// Lo que muestra la lista de organizaciones: todas, las de un plan, o las que tienen un plan de pago por seguir.
enum SubscriptionFilter {
  all(null),
  free(PlanTier.free),
  basic(PlanTier.basic),
  pro(PlanTier.pro),
  league(PlanTier.league),
  national(PlanTier.national),
  nationalPlus(PlanTier.nationalPlus),
  custom(PlanTier.custom),

  /// Un plan de pago que termina en pocos días, o que ya terminó y está en días de gracia.
  expiringSoon(null);

  const SubscriptionFilter(this.plan);

  /// El plan que muestra; null en «Todas» y en «Por vencer».
  final PlanTier? plan;

  String get translationKey => switch (this) {
    SubscriptionFilter.all => LocaleKeys.admin_billing_overview_all_plans,
    SubscriptionFilter.expiringSoon => LocaleKeys.admin_billing_overview_expiring_soon,
    _ => plan!.translationKey,
  };
}
