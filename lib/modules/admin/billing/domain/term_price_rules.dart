import 'package:sport_platform/modules/admin/billing/data/models/plan_price_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/billing_term.dart';

/// Lo que cuesta un plazo entero, en centavos: el precio que el propietario le fijó o, si no tiene, el precio habitual por
/// los meses del plazo (sin descuento).
int getTermAmountCents(PlanPriceModel price, BillingTerm term) {
  for (final termPrice in price.termPrices) {
    if (termPrice.term == term) return termPrice.amountCents;
  }
  return price.amountCents * term.months;
}

/// Cuánto menos cuesta un plazo que pagar el precio habitual cada mes, en porcentaje entero; null si no ahorra nada.
int? getTermSavingPercent({required int termAmountCents, required int monthlyAmountCents, required int months}) {
  final fullPrice = monthlyAmountCents * months;
  if (fullPrice <= 0 || termAmountCents >= fullPrice) return null;
  final percent = ((1 - termAmountCents / fullPrice) * 100).round();
  return percent >= 1 ? percent : null;
}

/// Lo que cuesta un mes de un plazo, en centavos (redondeado).
int getTermMonthlyEquivalentCents(int termAmountCents, int months) => (termAmountCents / months).round();
