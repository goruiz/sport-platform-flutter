import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los plazos largos que un plan de pago puede ofrecer con su propio precio (`BillingTerm` del backend). Cuentan meses de
/// calendario; el orden es el orden en que se muestran.
enum BillingTerm {
  quarterly('QUARTERLY', 3, LocaleKeys.admin_billing_terms_quarterly),
  semiannual('SEMIANNUAL', 6, LocaleKeys.admin_billing_terms_semiannual),
  annual('ANNUAL', 12, LocaleKeys.admin_billing_terms_annual);

  const BillingTerm(this.apiCode, this.months, this.translationKey);

  final String apiCode;
  final int months;
  final String translationKey;

  static BillingTerm? fromApi(String? code) {
    for (final term in values) {
      if (term.apiCode == code) return term;
    }
    return null;
  }
}

/// Lo más que puede costar un plazo, en centavos (repite `MAX_PRICE_CENTS` del backend).
const int maxTermPriceCents = 1000000;
