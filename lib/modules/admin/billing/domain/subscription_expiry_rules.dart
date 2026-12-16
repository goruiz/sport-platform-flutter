import 'package:sport_platform/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/local_date_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_expiry_kind.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_state.dart';

/// Desde estos días restantes (o menos) un plan de pago que termina se marca para seguimiento.
const int expiringSoonDays = 7;

final RegExp _midnightTime = RegExp(r'^00:00(:00(\.0+)?)?$');

/// Dónde está una organización frente al día en que termina su plan, listo para dibujar. [daysLeft] cuenta de hoy al último
/// día del plan (0 = termina hoy, negativo = ya terminó); los dos son null cuando no hay una fecha que seguir.
class SubscriptionExpiryView {
  final SubscriptionExpiryKind kind;
  final int? daysLeft;

  /// El último día del plan, como `yyyy-MM-dd`.
  final String? lastDay;

  const SubscriptionExpiryView({required this.kind, this.daysLeft, this.lastDay});
}

/// El último día del plan como `yyyy-MM-dd`. Un período que el propietario activa cubre el día elegido entero, así que el
/// backend guarda la medianoche que empieza el siguiente: esa medianoche es del día que sigue, no del último.
String getLastCoveredDay(String coveredUntil) {
  final parts = coveredUntil.split('T');
  final time = parts.length > 1 ? parts[1] : '00:00:00';
  return _midnightTime.hasMatch(time) ? addDaysToLocalDate(parts[0], -1) : parts[0];
}

/// Dónde está la organización frente al día en que termina su plan; [today] es `yyyy-MM-dd`.
SubscriptionExpiryView buildExpiryView(OrganizationSubscriptionModel subscription, String today) {
  if (subscription.state == SubscriptionState.forcedFree) return const SubscriptionExpiryView(kind: SubscriptionExpiryKind.none);
  if (subscription.state == SubscriptionState.forcedPro) return const SubscriptionExpiryView(kind: SubscriptionExpiryKind.noEndDate);
  final lastDay = getLastCoveredDay(subscription.coveredUntil);
  final daysLeft = countDaysBetween(today, lastDay);
  return SubscriptionExpiryView(kind: _resolveKind(subscription.state, daysLeft), daysLeft: daysLeft, lastDay: lastDay);
}

SubscriptionExpiryKind _resolveKind(SubscriptionState state, int daysLeft) {
  if (state == SubscriptionState.grace) return SubscriptionExpiryKind.grace;
  if (state == SubscriptionState.free) return SubscriptionExpiryKind.lapsed;
  return daysLeft <= expiringSoonDays ? SubscriptionExpiryKind.expiringSoon : SubscriptionExpiryKind.upcoming;
}

/// Un plan de pago que termina en pocos días o que ya terminó y está en gracia: los que el propietario debe perseguir.
bool needsFollowUp(SubscriptionExpiryView expiry) =>
    expiry.kind == SubscriptionExpiryKind.expiringSoon || expiry.kind == SubscriptionExpiryKind.grace;

/// El último día que cubre el plan hoy; null cuando la organización no está cubierta por fechas (Gratis o un plan fijado a mano).
String? getCoveredLastDay(OrganizationSubscriptionModel subscription, String today) {
  if (subscription.state.isForcedByHand) return null;
  final lastDay = getLastCoveredDay(subscription.coveredUntil);
  return lastDay.compareTo(today) >= 0 ? lastDay : null;
}
