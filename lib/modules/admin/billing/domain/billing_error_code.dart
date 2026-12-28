import 'package:de_rebote/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza una petición de planes y pagos (`BillingError`): llegan como el `message` de un 400
/// o como el motivo de un campo. El texto es nuestro; el código, suyo.
enum BillingErrorCode {
  noOrganization('NO_ORGANIZATION', LocaleKeys.admin_billing_errors_no_organization),
  noteRequired('NOTE_REQUIRED', LocaleKeys.admin_billing_errors_note_required),
  daysOutOfRange('DAYS_OUT_OF_RANGE', LocaleKeys.admin_billing_errors_days_out_of_range),
  invalidOverride('INVALID_OVERRIDE', LocaleKeys.admin_billing_errors_invalid_override),
  invalidStatus('INVALID_STATUS', LocaleKeys.admin_billing_errors_invalid_status),
  invalidPaymentMethod('INVALID_PAYMENT_METHOD', LocaleKeys.admin_billing_errors_invalid_payment_method),
  amountOutOfRange('AMOUNT_OUT_OF_RANGE', LocaleKeys.admin_billing_errors_amount_out_of_range),
  untilOutOfRange('UNTIL_OUT_OF_RANGE', LocaleKeys.admin_billing_errors_until_out_of_range),
  invalidPlan('INVALID_PLAN', LocaleKeys.admin_billing_errors_invalid_plan),
  priceOutOfRange('PRICE_OUT_OF_RANGE', LocaleKeys.admin_billing_errors_price_out_of_range),
  periodOutOfRange('PERIOD_OUT_OF_RANGE', LocaleKeys.admin_billing_errors_period_out_of_range),
  invalidCurrency('INVALID_CURRENCY', LocaleKeys.admin_billing_errors_invalid_currency),
  unknownFeature('UNKNOWN_FEATURE', LocaleKeys.admin_billing_errors_unknown_feature),
  limitOutOfRange('LIMIT_OUT_OF_RANGE', LocaleKeys.admin_billing_errors_limit_out_of_range),
  featureDuplicated('FEATURE_DUPLICATED', LocaleKeys.admin_billing_errors_feature_duplicated),
  unknownCapability('UNKNOWN_CAPABILITY', LocaleKeys.admin_billing_errors_unknown_capability),
  unknownTerm('UNKNOWN_TERM', LocaleKeys.admin_billing_errors_unknown_term),
  termDuplicated('TERM_DUPLICATED', LocaleKeys.admin_billing_errors_term_duplicated),
  discountOutOfRange('DISCOUNT_OUT_OF_RANGE', LocaleKeys.admin_billing_errors_discount_out_of_range),
  teamLimitOutOfRange('TEAM_LIMIT_OUT_OF_RANGE', LocaleKeys.admin_billing_errors_team_limit_out_of_range);

  const BillingErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}

/// Lo más que mueve una corrección manual de días, un año hacia cada lado (repite `MAX_ADJUSTMENT_DAYS` del backend).
const int maxAdjustmentDays = 365;

/// Lo más que puede valer un pago registrado a mano, en centavos (repite `MAX_PAYMENT_CENTS` del backend).
const int maxPaymentCents = 1000000;

/// Dos años desde hoy: así un pago anual aún cabe cuando ya hay un año cubierto (repite `MAX_UNTIL_DAYS_AHEAD`).
const int maxUntilDaysAhead = 732;

/// Lo más largo que puede ser la nota de un pago (la columna `payments.note`).
const int maxPaymentNoteLength = 300;
