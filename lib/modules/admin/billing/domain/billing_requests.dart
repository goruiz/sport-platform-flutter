import 'package:de_rebote/modules/admin/billing/domain/billing_term.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_capability.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_feature.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';
import 'package:de_rebote/modules/admin/billing/domain/payment_method.dart';

/// Activa un plan de pago a mano: cuál, cuánto entró (0 en una cortesía), cómo se pagó y el último día del plan (un
/// `LocalDate`, `yyyy-MM-dd`). El plan vuelve a Gratis solo al día siguiente. [teamLimit] son los equipos acordados: solo
/// viaja en un plan que no los fija (ver `PlanTier.needsTeamLimit`).
class ManualPaymentRequest {
  final PlanTier plan;
  final ManualPaymentMethod method;
  final int amountCents;
  final String until;
  final String? note;
  final int? teamLimit;

  const ManualPaymentRequest({
    required this.plan,
    required this.method,
    required this.amountCents,
    required this.until,
    this.note,
    this.teamLimit,
  });

  Map<String, dynamic> toJson() => {
    'plan': plan.apiCode,
    'method': method.apiCode,
    'amountCents': amountCents,
    'until': until,
    'note': note,
    'teamLimit': ?teamLimit,
  };
}

/// Suma (positivo) o quita (negativo) días de cobertura a una organización, con el motivo.
class CoverageAdjustmentRequest {
  final int days;
  final String note;

  const CoverageAdjustmentRequest({required this.days, required this.note});

  Map<String, dynamic> toJson() => {'days': days, 'note': note};
}

/// Lo que el propietario cambia en un plan. El precio, la moneda, el período y los precios por plazo solo valen en un plan con
/// precio de lista (en Gratis y en «A medida» van en null).
class PlanUpdateRequest {
  final String? name;
  final String? description;
  final int? priceCents;
  final String? currency;
  final int? periodDays;

  /// El descuento de cada plazo con oferta; uno que no está no tiene. Null en un plan sin precio de lista.
  final Map<BillingTerm, int>? termDiscountPercents;

  /// Todos los límites del plan; uno que falta es ilimitado.
  final Map<PlanFeature, int> limits;

  /// Todo lo que incluye el plan; una capacidad que falta no está incluida.
  final List<PlanCapability> capabilities;

  const PlanUpdateRequest({
    this.name,
    this.description,
    this.priceCents,
    this.currency,
    this.periodDays,
    this.termDiscountPercents,
    required this.limits,
    required this.capabilities,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'priceCents': priceCents,
    'currency': currency,
    'periodDays': periodDays,
    'termDiscounts': termDiscountPercents?.entries.map((entry) => {'term': entry.key.apiCode, 'discountPercent': entry.value}).toList(),
    'limits': limits.entries.map((entry) => {'feature': entry.key.apiCode, 'value': entry.value}).toList(),
    'capabilities': capabilities.map((capability) => capability.apiCode).toList(),
  };
}

/// Un cambio que el propietario pidió sobre una organización y que espera su «¿Estás seguro?» antes de enviarse.
sealed class PendingBillingChange {
  const PendingBillingChange();
}

final class ActivatePlanChange extends PendingBillingChange {
  final ManualPaymentRequest request;

  const ActivatePlanChange(this.request);
}

final class SwitchToFreeChange extends PendingBillingChange {
  final String note;

  const SwitchToFreeChange(this.note);
}

final class AdjustCoverageChange extends PendingBillingChange {
  final CoverageAdjustmentRequest request;

  const AdjustCoverageChange(this.request);
}
