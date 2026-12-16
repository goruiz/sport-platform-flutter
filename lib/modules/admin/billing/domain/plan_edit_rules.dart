import 'package:sport_platform/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/billing_requests.dart';
import 'package:sport_platform/modules/admin/billing/domain/billing_term.dart';
import 'package:sport_platform/modules/admin/billing/domain/money_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_capability.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_feature.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_tier.dart';

/// Con lo que arranca el formulario cuando el plan aún no tiene precio.
const int defaultPlanPeriodDays = 30;
const String defaultPlanCurrency = 'USD';

/// Los límites de lo que se escribe al editar un plan (repiten los del backend).
const int maxPlanPeriodDays = 366;
const int planNameMaxLength = 100;
const int planDescriptionMaxLength = 500;
const double minPlanPriceAmount = 0.01;

final RegExp _currencyCode = RegExp(r'^[A-Za-z]{3}$');

/// Lo que el formulario de un plan tiene escrito. Solo trae lo que está activado: un límite que no está en [limits] es
/// ilimitado, un plazo que no está en [termPrices] no tiene oferta y una capacidad que no está en [capabilities] no se incluye.
class PlanEditDraft {
  final String name;
  final String description;

  /// En unidades («15.50»), no en centavos.
  final double? price;
  final String currency;
  final int? periodDays;
  final Map<BillingTerm, double> termPrices;
  final Map<PlanFeature, int> limits;
  final Set<PlanCapability> capabilities;

  const PlanEditDraft({
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.periodDays,
    required this.termPrices,
    required this.limits,
    required this.capabilities,
  });
}

/// Lo que el formulario muestra de un plan: sus textos, su precio, sus plazos, sus límites y lo que incluye.
PlanEditDraft buildPlanEditDraft(PlanOfferModel offer) {
  final price = offer.price;
  return PlanEditDraft(
    name: offer.name ?? '',
    description: offer.description ?? '',
    price: price == null ? null : fromCents(price.amountCents),
    currency: price?.currency ?? defaultPlanCurrency,
    periodDays: price?.periodDays ?? defaultPlanPeriodDays,
    termPrices: {for (final termPrice in price?.termPrices ?? const []) termPrice.term: fromCents(termPrice.amountCents)},
    limits: {for (final limit in offer.limits) limit.feature: limit.value},
    capabilities: offer.capabilities.toSet(),
  );
}

/// Solo viaja lo activado (el backend lee un límite que falta como ilimitado y una capacidad que falta como no incluida), y el
/// precio, la moneda, el período y los plazos solo en un plan de pago. Los textos vacíos se envían como null: así se muestra
/// el texto por defecto.
PlanUpdateRequest buildPlanUpdateRequest(PlanEditDraft draft, PlanTier plan) {
  final isPaid = plan.isPaid;
  final price = draft.price;
  return PlanUpdateRequest(
    name: _blankToNull(draft.name),
    description: _blankToNull(draft.description),
    priceCents: isPaid && price != null ? toCents(price) : null,
    currency: isPaid ? draft.currency.trim().toUpperCase() : null,
    periodDays: isPaid ? draft.periodDays : null,
    termPriceCents: isPaid
        ? {
            for (final term in BillingTerm.values)
              if (draft.termPrices[term] != null) term: toCents(draft.termPrices[term]!),
          }
        : null,
    limits: {
      for (final feature in PlanFeature.values)
        if (draft.limits[feature] != null) feature: draft.limits[feature]!,
    },
    capabilities: PlanCapability.values.where(draft.capabilities.contains).toList(),
  );
}

String? _blankToNull(String text) => text.trim().isEmpty ? null : text.trim();

bool isPlanCurrencyValid(String currency) => _currencyCode.hasMatch(currency.trim());

bool isPlanPriceValid(double? price) => price != null && price >= minPlanPriceAmount && price <= fromCents(maxTermPriceCents);

bool isPlanPeriodValid(int? days) => days != null && days >= 1 && days <= maxPlanPeriodDays;

bool isPlanLimitValid(int? value) => value != null && value >= 1 && value <= maxPlanLimitValue;
