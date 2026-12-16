import 'package:sport_platform/modules/admin/billing/data/models/my_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_feature.dart';

/// Un límite del plan junto a lo que la organización usa de él.
class PlanUsageLine {
  final PlanFeature feature;
  final int used;

  /// Null cuando el plan no tiene límite para esto.
  final int? limit;

  /// Cuántos elementos están pasados del límite y bloqueados.
  final int lockedCount;

  const PlanUsageLine({required this.feature, required this.used, required this.limit, required this.lockedCount});

  /// Qué parte del límite se usa, de 0 a 1; null cuando no hay límite.
  double? get usedFraction {
    final limit = this.limit;
    if (limit == null || limit <= 0) return null;
    return (used / limit).clamp(0.0, 1.0);
  }

  bool get hasLockedItems => lockedCount > 0;
}

/// Cada límite de la lista, en su orden, con el uso que respondió el backend (uno que no mencionó cuenta como sin usar).
List<PlanUsageLine> buildPlanUsageLines(MySubscriptionModel subscription) => [
  for (final feature in PlanFeature.values)
    PlanUsageLine(
      feature: feature,
      used: subscription.usageOf(feature)?.used ?? 0,
      limit: subscription.usageOf(feature)?.limit,
      lockedCount: subscription.usageOf(feature)?.lockedCount ?? 0,
    ),
];
