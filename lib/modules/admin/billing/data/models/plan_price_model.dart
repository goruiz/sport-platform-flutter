import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/billing/domain/billing_term.dart';

/// Lo que cuesta un plazo largo entero de un plan de pago (en centavos) y cuántos meses cubre.
class TermPriceModel {
  final BillingTerm term;
  final int months;
  final int amountCents;

  const TermPriceModel({required this.term, required this.months, required this.amountCents});

  /// Null si el plazo es uno que esta versión no conoce.
  static TermPriceModel? tryParse(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'precio de un plazo');
    final term = BillingTerm.fromApi(reader.optionalString('term'));
    if (term == null) return null;
    return TermPriceModel(term: term, months: reader.requiredInt('months'), amountCents: reader.requiredInt('amountCents'));
  }
}

/// Lo que cuesta un período de un plan de pago (en centavos) y cuántos días cubre, más el precio de cada plazo largo que el
/// propietario fijó. Un plazo que no está en la lista no tiene oferta: cuesta el precio habitual por sus meses.
class PlanPriceModel {
  final int amountCents;
  final String currency;
  final int periodDays;
  final List<TermPriceModel> termPrices;

  const PlanPriceModel({required this.amountCents, required this.currency, required this.periodDays, this.termPrices = const []});

  factory PlanPriceModel.fromReader(JsonReader reader) => PlanPriceModel(
    amountCents: reader.requiredInt('amountCents'),
    currency: reader.requiredString('currency'),
    periodDays: reader.requiredInt('periodDays'),
    termPrices: reader.list('termPrices', TermPriceModel.tryParse),
  );
}
