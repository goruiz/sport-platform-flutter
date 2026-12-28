import 'package:de_rebote/core/network/json_reader.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_term.dart';

/// Lo que cuesta un plazo largo entero de un plan de pago (en centavos), cuántos meses cubre y el descuento con que se calculó.
class TermPriceModel {
  final BillingTerm term;
  final int months;
  final int amountCents;

  /// Porcentaje de descuento sobre el precio mensual que escribió el propietario; el backend calcula [amountCents] con él.
  final int discountPercent;

  const TermPriceModel({required this.term, required this.months, required this.amountCents, required this.discountPercent});

  /// Null si el plazo es uno que esta versión no conoce.
  static TermPriceModel? tryParse(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'precio de un plazo');
    final term = BillingTerm.fromApi(reader.optionalString('term'));
    if (term == null) return null;
    return TermPriceModel(
      term: term,
      months: reader.requiredInt('months'),
      amountCents: reader.requiredInt('amountCents'),
      discountPercent: reader.requiredInt('discountPercent'),
    );
  }
}

/// Lo que cuesta un período de un plan de pago (en centavos) y cuántos días cubre, más el precio de cada plazo largo.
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
