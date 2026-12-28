import 'package:easy_localization/easy_localization.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/modules/admin/billing/data/models/payment_model.dart';
import 'package:de_rebote/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:de_rebote/modules/admin/billing/data/models/plan_price_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_error_code.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_requests.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_term.dart';
import 'package:de_rebote/modules/admin/billing/domain/local_date_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/money_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_feature.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_expiry_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_expiry_kind.dart';
import 'package:de_rebote/modules/admin/billing/domain/term_price_rules.dart';
import 'package:de_rebote/modules/admin/shared/data/admin_failure.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_action.dart';

/// La unidad de una duración escrita («30 días», «3 meses»).
enum DurationUnit { day, month }

/// Una duración escrita en el idioma activo. El diccionario no tiene plurales, así que la unidad lleva su singular y su plural.
String describeDuration(int amount, DurationUnit unit) {
  final isSingular = amount == 1;
  final key = switch (unit) {
    DurationUnit.day => isSingular ? LocaleKeys.admin_billing_duration_day_one : LocaleKeys.admin_billing_duration_day_other,
    DurationUnit.month => isSingular ? LocaleKeys.admin_billing_duration_month_one : LocaleKeys.admin_billing_duration_month_other,
  };
  return key.tr(namedArgs: {'count': '$amount'});
}

/// Qué tan lejos queda un día: «hoy», «mañana», «dentro de 5 días», «hace 3 días».
String describeRelativeDays(int days) => switch (days) {
  0 => LocaleKeys.admin_billing_relative_today.tr(),
  1 => LocaleKeys.admin_billing_relative_tomorrow.tr(),
  -1 => LocaleKeys.admin_billing_relative_yesterday.tr(),
  > 1 => LocaleKeys.admin_billing_relative_in_days.tr(namedArgs: {'count': '$days'}),
  _ => LocaleKeys.admin_billing_relative_days_ago.tr(namedArgs: {'count': '${-days}'}),
};

/// Un día `yyyy-MM-dd` escrito en el idioma activo («31 dic 2026»).
String formatLocalDate(String date, String locale) => DateFormat.yMMMd(locale).format(parseLocalDate(date));

String formatDateTime(DateTime moment, String locale) => DateFormat.yMMMd(locale).add_Hm().format(moment);

/// El nombre de un plan: el que escribió el propietario o, sin él, el de su tipo.
String describePlanName(PlanOfferModel offer) => offer.name ?? offer.plan.translationKey.tr();

/// La descripción de un plan: la que escribió el propietario o, sin ella, la de su tipo.
String describePlanDescription(PlanOfferModel offer) {
  final description = offer.description;
  return description == null || description.isEmpty ? offer.plan.descriptionKey.tr() : description;
}

/// Lo que cuesta un período de un plan. Un plan sin precio es «Gratis» o, si es de pago, «A cotizar».
String describePlanPrice(PlanOfferModel offer, String locale) {
  final price = offer.price;
  if (price == null) {
    final key = offer.plan.isPaid ? LocaleKeys.admin_billing_plans_price_on_request : LocaleKeys.admin_billing_plans_free_price;
    return key.tr();
  }
  final period = LocaleKeys.admin_billing_plans_per_period.tr(namedArgs: {'period': describeDuration(price.periodDays, DurationUnit.day)});
  return '${formatMoney(price.amountCents, price.currency, locale)} $period';
}

/// Un límite escrito para el idioma; un límite que el plan no tiene dice «Sin límite».
String describeLimit(int? limit) => limit == null ? LocaleKeys.admin_billing_plans_unlimited.tr() : '$limit';

/// Un límite de un plan en oferta. El total de equipos de un plan que no lo fija se acuerda con cada organización, así que no
/// es «Sin límite».
String describeOfferLimit(PlanOfferModel offer, PlanFeature feature) {
  final limit = offer.limitOf(feature);
  if (limit == null && feature == PlanFeature.maxTeams && offer.plan.needsTeamLimit) {
    return LocaleKeys.admin_billing_plans_agreed_limit.tr();
  }
  return describeLimit(limit);
}

/// Un plazo largo de un plan, ya redactado: su nombre, su precio y cuánto menos cuesta.
class PlanTermText {
  final String name;
  final String price;
  final String? saving;

  const PlanTermText({required this.name, required this.price, this.saving});
}

List<PlanTermText> describeTerms(PlanPriceModel price, String locale) {
  return [
    for (final term in BillingTerm.values) _describeTerm(price, term, locale),
  ];
}

PlanTermText _describeTerm(PlanPriceModel price, BillingTerm term, String locale) {
  final amountCents = getTermAmountCents(price, term);
  final percent = getTermDiscountPercent(price, term);
  return PlanTermText(
    name: LocaleKeys.admin_billing_plans_term_name.tr(
      namedArgs: {'term': term.translationKey.tr(), 'duration': describeDuration(term.months, DurationUnit.month)},
    ),
    price: formatMoney(amountCents, price.currency, locale),
    saving: percent == null ? null : LocaleKeys.admin_billing_plans_term_saving.tr(namedArgs: {'percent': '$percent'}),
  );
}

/// Cómo se pagó un pago: el medio conocido, o tal como lo mandó el backend si esta versión no lo conoce.
String describeProvider(PaymentModel payment) => payment.method?.translationKey.tr() ?? payment.provider;

/// Dónde está una organización frente al día en que termina su plan, en una frase («Vence dentro de 5 días»); null si no hay día.
String describeExpiry(SubscriptionExpiryView view) {
  final daysLeft = view.daysLeft;
  final key = view.kind.translationKey;
  return daysLeft == null ? key.tr() : key.tr(namedArgs: {'when': describeRelativeDays(daysLeft)});
}

/// Si la frase de vencimiento habla de un día concreto (y entonces vale la pena mostrar también la fecha).
bool expiryHasDate(SubscriptionExpiryView view) => view.kind != SubscriptionExpiryKind.noEndDate && view.kind != SubscriptionExpiryKind.none;

/// El motivo de un rechazo de planes y pagos: nuestro texto para el código del backend, o el genérico de la pantalla.
String describeBillingFailure(AdminFailure failure, {required String fallbackKey}) {
  final known = failure.firstOf(BillingErrorCode.values, (code) => code.apiCode);
  return known?.translationKey.tr() ?? describeFailure(failure, fallbackKey: fallbackKey);
}

/// Lo que se pregunta antes de enviar un cambio: qué va a pasar, qué significa y qué dice el botón.
class BillingConfirmation {
  final String message;
  final String? detail;
  final String confirmLabel;

  /// Lo más difícil de deshacer se pregunta en rojo.
  final bool isDanger;

  const BillingConfirmation({required this.message, required this.detail, required this.confirmLabel, this.isDanger = false});
}

/// Qué preguntar antes de enviar [change] sobre [organizationName]; [currency] es la del plan que se activa.
BillingConfirmation buildBillingConfirmation(PendingBillingChange change, {required String organizationName, required String currency, required String locale}) {
  return switch (change) {
    ActivatePlanChange(:final request) => _describeActivation(request, organizationName, currency, locale),
    SwitchToFreeChange() => BillingConfirmation(
      message: LocaleKeys.admin_billing_confirm_free_message.tr(namedArgs: {'organization': organizationName}),
      detail: LocaleKeys.admin_billing_confirm_free_detail.tr(),
      confirmLabel: LocaleKeys.admin_billing_confirm_free_confirm.tr(),
      isDanger: true,
    ),
    AdjustCoverageChange(:final request) => _describeAdjustment(request, organizationName),
  };
}

/// Guardar un plan editado rige para todas las organizaciones a la vez, y la pregunta lo dice.
BillingConfirmation buildPlanEditConfirmation(PlanTier plan) => BillingConfirmation(
  message: LocaleKeys.admin_billing_confirm_plan_edit_message.tr(namedArgs: {'plan': plan.translationKey.tr()}),
  detail: LocaleKeys.admin_billing_confirm_plan_edit_detail.tr(),
  confirmLabel: LocaleKeys.admin_billing_confirm_plan_edit_confirm.tr(),
);

BillingConfirmation _describeActivation(ManualPaymentRequest request, String organizationName, String currency, String locale) {
  final date = formatLocalDate(request.until, locale);
  final teamLimit = request.teamLimit;
  final payment = request.method.movesMoney
      ? LocaleKeys.admin_billing_confirm_activate_detail.tr(
          namedArgs: {
            'amount': formatMoney(request.amountCents, currency, locale),
            'method': request.method.translationKey.tr(),
            'date': date,
          },
        )
      : LocaleKeys.admin_billing_confirm_activate_detail_courtesy.tr(namedArgs: {'date': date});
  final detail = teamLimit == null
      ? payment
      : '$payment ${LocaleKeys.admin_billing_confirm_activate_team_limit.tr(namedArgs: {'count': '$teamLimit'})}';
  return BillingConfirmation(
    message: LocaleKeys.admin_billing_confirm_activate_message.tr(
      namedArgs: {'plan': request.plan.translationKey.tr(), 'organization': organizationName, 'date': date},
    ),
    detail: detail,
    confirmLabel: LocaleKeys.admin_billing_confirm_activate_confirm.tr(),
  );
}

/// Quitar días es lo más difícil de deshacer, así que se pregunta en rojo.
BillingConfirmation _describeAdjustment(CoverageAdjustmentRequest request, String organizationName) {
  final isRemoval = request.days < 0;
  return BillingConfirmation(
    message: (isRemoval ? LocaleKeys.admin_billing_confirm_adjust_message_remove : LocaleKeys.admin_billing_confirm_adjust_message_add).tr(
      namedArgs: {'days': describeDuration(request.days.abs(), DurationUnit.day), 'organization': organizationName},
    ),
    detail: LocaleKeys.admin_billing_confirm_adjust_detail.tr(),
    confirmLabel: LocaleKeys.admin_billing_confirm_adjust_confirm.tr(),
    isDanger: isRemoval,
  );
}
