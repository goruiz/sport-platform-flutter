import 'package:de_rebote/core/constants/locale_keys.g.dart';

/// Los plazos largos que un plan de pago puede ofrecer con un descuento (`BillingTerm` del backend). Cuentan meses de
/// calendario; el orden es el orden en que se muestran.
enum BillingTerm {
  quarterly('QUARTERLY', 3, 10, LocaleKeys.admin_billing_terms_quarterly),
  semiannual('SEMIANNUAL', 6, 15, LocaleKeys.admin_billing_terms_semiannual),
  annual('ANNUAL', 12, 20, LocaleKeys.admin_billing_terms_annual);

  const BillingTerm(this.apiCode, this.months, this.defaultDiscountPercent, this.translationKey);

  final String apiCode;
  final int months;

  /// El descuento del plazo mientras el propietario no escriba uno (repite `BillingTerm` del backend).
  final int defaultDiscountPercent;
  final String translationKey;

  static BillingTerm? fromApi(String? code) {
    for (final term in values) {
      if (term.apiCode == code) return term;
    }
    return null;
  }
}

/// Lo más que puede costar un plan o un plazo, en centavos (repite `MAX_PRICE_CENTS` del backend).
const int maxTermPriceCents = 1000000;

/// El rango del descuento de un plazo, en porcentaje entero (repite los límites del backend).
const int minTermDiscountPercent = 1;
const int maxTermDiscountPercent = 90;
