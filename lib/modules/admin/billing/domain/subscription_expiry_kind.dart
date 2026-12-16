import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Dónde está una organización frente al día en que termina su plan de pago: lo que el propietario debe perseguir.
enum SubscriptionExpiryKind {
  /// Plan de pago con una fecha de fin todavía lejana.
  upcoming(LocaleKeys.admin_billing_expiry_ends, StatusTone.mute),

  /// Termina en pocos días (ver `expiringSoonDays`).
  expiringSoon(LocaleKeys.admin_billing_expiry_ends, StatusTone.warn),

  /// La fecha pasó y aún conserva el plan por los días de gracia.
  grace(LocaleKeys.admin_billing_expiry_grace, StatusTone.warn),

  /// La fecha pasó y ya está en Gratis.
  lapsed(LocaleKeys.admin_billing_expiry_ended, StatusTone.mute),

  /// Un plan de pago fijado a mano cuando aún no tenía fecha de fin: no termina solo.
  noEndDate(LocaleKeys.admin_billing_expiry_no_end_date, StatusTone.warn),

  /// Gratis fijado a mano: no hay fecha que seguir.
  none(LocaleKeys.admin_billing_expiry_none, StatusTone.mute);

  const SubscriptionExpiryKind(this.translationKey, this.tone);

  final String translationKey;
  final StatusTone tone;
}
