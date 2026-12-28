import 'package:de_rebote/modules/admin/billing/data/models/plan_price_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_term.dart';

/// Lo que cuesta un plazo entero, en centavos: el precio que el propietario le fijó o, si no tiene, el precio habitual por
/// los meses del plazo (sin descuento).
int getTermAmountCents(PlanPriceModel price, BillingTerm term) {
  for (final termPrice in price.termPrices) {
    if (termPrice.term == term) return termPrice.amountCents;
  }
  return price.amountCents * term.months;
}

const int _priceEndingCents = 99;
const int _centsPerUnit = 100;

/// El precio de un plazo con descuento, bajado al importe terminado en .99 más cercano. Repite `TermPrice` del backend, que
/// es quien decide: aquí solo se le enseña el precio al propietario mientras escribe.
int getDiscountedTermCents({required int monthlyAmountCents, required int months, required int discountPercent}) {
  final discounted = monthlyAmountCents * months * (100 - discountPercent) ~/ 100;
  if (discounted < _priceEndingCents) return discounted;
  final nextCent = discounted + 1;
  return nextCent - nextCent % _centsPerUnit - 1;
}

/// El descuento que el propietario le dio al plazo, tal como lo escribió. El precio se baja hasta terminar en .99, así que
/// lo que de verdad se ahorra nunca es menos que esto.
int? getTermDiscountPercent(PlanPriceModel price, BillingTerm term) {
  for (final termPrice in price.termPrices) {
    if (termPrice.term == term) return termPrice.discountPercent;
  }
  return null;
}

/// Lo que cuesta un mes de un plazo, en centavos (redondeado).
int getTermMonthlyEquivalentCents(int termAmountCents, int months) => (termAmountCents / months).round();
