import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/theme/status_tone.dart';

/// El plan que rige a una organización ahora (`PlanTier` del backend): Gratis es la base y cada plan de pago la mejora.
/// [custom] («A medida») es de pago pero no tiene precio de lista: se cotiza y sus equipos se acuerdan al activarlo.
enum PlanTier {
  free('FREE', LocaleKeys.admin_billing_plan_free, LocaleKeys.admin_billing_plan_description_free, StatusTone.mute),
  basic('BASIC', LocaleKeys.admin_billing_plan_basic, LocaleKeys.admin_billing_plan_description_basic, StatusTone.info),
  pro('PRO', LocaleKeys.admin_billing_plan_pro, LocaleKeys.admin_billing_plan_description_pro, StatusTone.ok),
  league('LEAGUE', LocaleKeys.admin_billing_plan_league, LocaleKeys.admin_billing_plan_description_league, StatusTone.ok),
  national('NATIONAL', LocaleKeys.admin_billing_plan_national, LocaleKeys.admin_billing_plan_description_national, StatusTone.ok),
  nationalPlus(
    'NATIONAL_PLUS',
    LocaleKeys.admin_billing_plan_national_plus,
    LocaleKeys.admin_billing_plan_description_national_plus,
    StatusTone.ok,
  ),
  custom('CUSTOM', LocaleKeys.admin_billing_plan_custom, LocaleKeys.admin_billing_plan_description_custom, StatusTone.ok);

  const PlanTier(this.apiCode, this.translationKey, this.descriptionKey, this.tone);

  final String apiCode;
  final String translationKey;

  /// La descripción que se muestra cuando el propietario no escribió una.
  final String descriptionKey;
  final StatusTone tone;

  bool get isPaid => this != PlanTier.free;

  /// Si se vende a un precio publicado. Que un plan sea de pago no significa que lo tenga.
  bool get hasListPrice => isPaid && this != PlanTier.custom;

  /// Si al activarlo hay que decir cuántos equipos incluye, porque el plan no lo fija.
  bool get needsTeamLimit => this == PlanTier.custom;

  /// Los planes de pago, en el orden en que se listan.
  static const List<PlanTier> paidTiers = [basic, pro, league, national, nationalPlus, custom];

  /// Todos los planes, en el orden en que se listan.
  static const List<PlanTier> listed = [free, ...paidTiers];

  /// Null si el backend manda un plan que esta versión de la app no conoce.
  static PlanTier? fromApi(String? code) {
    for (final tier in values) {
      if (tier.apiCode == code) return tier;
    }
    return null;
  }
}
