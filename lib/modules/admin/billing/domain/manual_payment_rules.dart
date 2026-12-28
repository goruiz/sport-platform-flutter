import 'package:de_rebote/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:de_rebote/modules/admin/billing/data/models/plan_price_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_error_code.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_requests.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_term.dart';
import 'package:de_rebote/modules/admin/billing/domain/local_date_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/money_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/payment_method.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_edit_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_expiry_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/term_price_rules.dart';

/// Lo que ofrecen los atajos de fecha, en orden: el período habitual (`null`) y cada plazo largo.
final List<BillingTerm?> paymentShortcutTerms = [null, ...BillingTerm.values];

/// Lo que rellena un atajo: el último día del plan y lo que cuesta ese tramo (en unidades; null si no se conoce el precio).
class PaymentSuggestion {
  final String until;
  final double? amount;

  const PaymentSuggestion({required this.until, required this.amount});
}

/// El día desde el que cuenta un período nuevo: el último día ya cubierto si aún no llegó (pagar antes no pierde nada) o hoy.
String getPeriodBaseDay(OrganizationSubscriptionModel subscription, String today) => getCoveredLastDay(subscription, today) ?? today;

/// El primer día que se puede elegir como último del plan. Renovar lo que ya tiene debe sumar días a lo cubierto; pasar a
/// otro plan, o acordar otro número de equipos ([teamLimit]), puede conservar el mismo último día.
String getEarliestUntilDay(OrganizationSubscriptionModel subscription, String today, PlanTier plan, {int? teamLimit}) {
  final coveredLastDay = getCoveredLastDay(subscription, today);
  if (coveredLastDay == null) return today;
  final changesTeamLimit = plan.needsTeamLimit && teamLimit != null && teamLimit != subscription.customTeamLimit;
  final isRenewal = subscription.plan == plan && !changesTeamLimit;
  return isRenewal ? addDaysToLocalDate(coveredLastDay, 1) : coveredLastDay;
}

/// El último día que se puede elegir: dos años desde hoy.
String getLatestUntilDay(String today) => addDaysToLocalDate(today, maxUntilDaysAhead);

/// El último día del plan y el monto de un período habitual ([term] null: sus días al precio habitual) o de un plazo largo (sus
/// meses de calendario al precio del plazo).
PaymentSuggestion suggestPayment(OrganizationSubscriptionModel subscription, String today, PlanPriceModel? price, BillingTerm? term) {
  final baseDay = getPeriodBaseDay(subscription, today);
  if (term != null) {
    return PaymentSuggestion(
      until: addMonthsToLocalDate(baseDay, term.months),
      amount: price == null ? null : fromCents(getTermAmountCents(price, term)),
    );
  }
  return PaymentSuggestion(
    until: addDaysToLocalDate(baseDay, price?.periodDays ?? defaultPlanPeriodDays),
    amount: price == null ? null : fromCents(price.amountCents),
  );
}

/// La moneda del monto (la del plan elegido), para la etiqueta del campo.
String getPaymentCurrency(PlanPriceModel? price) => price?.currency ?? defaultPlanCurrency;

bool isPaymentAmountValid(double? amount) => amount != null && amount >= minPlanPriceAmount && amount <= fromCents(maxPaymentCents);

/// Los días `yyyy-MM-dd` se comparan como texto: es el mismo orden que el del calendario.
bool isUntilDayValid(String until, {required String earliest, required String latest}) =>
    until.compareTo(earliest) >= 0 && until.compareTo(latest) <= 0;

/// Los equipos acordados tienen los mismos topes que cualquier límite de un plan.
bool isTeamLimitValid(int? teamLimit) => isPlanLimitValid(teamLimit);

/// Una cortesía no mueve dinero, así que siempre va con monto 0 sea lo que sea que el campo tuviera. Los equipos acordados se
/// descartan en un plan que fija los suyos.
ManualPaymentRequest buildManualPaymentRequest({
  required PlanTier plan,
  required ManualPaymentMethod method,
  required double? amount,
  required String until,
  required String note,
  int? teamLimit,
}) {
  final trimmedNote = note.trim();
  return ManualPaymentRequest(
    plan: plan,
    method: method,
    amountCents: method.movesMoney ? toCents(amount ?? 0) : 0,
    until: until,
    note: trimmedNote.isEmpty ? null : trimmedNote,
    teamLimit: plan.needsTeamLimit ? teamLimit : null,
  );
}
