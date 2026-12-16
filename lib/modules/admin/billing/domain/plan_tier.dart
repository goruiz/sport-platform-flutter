import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// El plan que rige a una organización ahora (`PlanTier` del backend): Gratis es la base y cada plan de pago la mejora.
enum PlanTier {
  free('FREE', LocaleKeys.admin_billing_plan_free, StatusTone.mute),
  basic('BASIC', LocaleKeys.admin_billing_plan_basic, StatusTone.info),
  pro('PRO', LocaleKeys.admin_billing_plan_pro, StatusTone.ok),
  league('LEAGUE', LocaleKeys.admin_billing_plan_league, StatusTone.ok);

  const PlanTier(this.apiCode, this.translationKey, this.tone);

  final String apiCode;
  final String translationKey;
  final StatusTone tone;

  bool get isPaid => this != PlanTier.free;

  /// Los planes de pago, del más barato al más caro: el orden en que se listan.
  static const List<PlanTier> paidTiers = [basic, pro, league];

  /// Todos los planes, en el orden en que se listan.
  static const List<PlanTier> listed = [free, basic, pro, league];

  /// Null si el backend manda un plan que esta versión de la app no conoce.
  static PlanTier? fromApi(String? code) {
    for (final tier in values) {
      if (tier.apiCode == code) return tier;
    }
    return null;
  }
}
