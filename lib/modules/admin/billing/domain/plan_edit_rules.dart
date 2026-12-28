import 'package:de_rebote/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_requests.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_term.dart';
import 'package:de_rebote/modules/admin/billing/domain/money_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_capability.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_feature.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';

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
/// ilimitado, un plazo que no está en [termDiscounts] no tiene oferta y una capacidad que no está en [capabilities] no se incluye.
class PlanEditDraft {
  final String name;
  final String description;

  /// En unidades («15.50»), no en centavos.
  final double? price;
  final String currency;
  final int? periodDays;

  /// El porcentaje de descuento sobre el precio mensual de cada plazo con oferta.
  final Map<BillingTerm, int> termDiscounts;
  final Map<PlanFeature, int> limits;
  final Set<PlanCapability> capabilities;

  const PlanEditDraft({
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.periodDays,
    required this.termDiscounts,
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
    termDiscounts: {for (final termPrice in price?.termPrices ?? const []) termPrice.term: termPrice.discountPercent},
    limits: {for (final limit in offer.limits) limit.feature: limit.value},
    capabilities: offer.capabilities.toSet(),
  );
}

/// Solo viaja lo activado (el backend lee un límite que falta como ilimitado y una capacidad que falta como no incluida), y el
/// precio, la moneda, el período y los plazos solo en un plan con precio de lista. Los textos vacíos se envían como null: así se muestra
/// el texto por defecto.
PlanUpdateRequest buildPlanUpdateRequest(PlanEditDraft draft, PlanTier plan) {
  final hasPrice = plan.hasListPrice;
  final price = draft.price;
  return PlanUpdateRequest(
    name: _blankToNull(draft.name),
    description: _blankToNull(draft.description),
    priceCents: hasPrice && price != null ? toCents(price) : null,
    currency: hasPrice ? draft.currency.trim().toUpperCase() : null,
    periodDays: hasPrice ? draft.periodDays : null,
    termDiscountPercents: hasPrice
        ? {
            for (final term in BillingTerm.values)
              if (draft.termDiscounts[term] != null) term: draft.termDiscounts[term]!,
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

bool isTermDiscountValid(int? percent) => percent != null && percent >= minTermDiscountPercent && percent <= maxTermDiscountPercent;

bool isPlanPeriodValid(int? days) => days != null && days >= 1 && days <= maxPlanPeriodDays;

bool isPlanLimitValid(int? value) => value != null && value >= 1 && value <= maxPlanLimitValue;
