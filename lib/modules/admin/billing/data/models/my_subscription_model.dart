import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/billing/data/models/billing_json.dart';
import 'package:sport_platform/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/plan_price_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_capability.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_feature.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_tier.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_state.dart';

/// Cuánto usa la organización de un límite de su plan. [limit] es null cuando el plan no lo tiene.
class PlanUsageModel {
  final PlanFeature feature;
  final int used;
  final int? limit;

  /// Cuántos elementos están pasados del límite y bloqueados hasta que el plan los cubra otra vez o se borren.
  final int lockedCount;

  const PlanUsageModel({required this.feature, required this.used, this.limit, this.lockedCount = 0});

  /// Null si el límite es uno que esta versión no conoce.
  static PlanUsageModel? tryParse(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'uso del plan');
    final feature = PlanFeature.fromApi(reader.optionalString('feature'));
    if (feature == null) return null;
    return PlanUsageModel(
      feature: feature,
      used: reader.requiredInt('used'),
      limit: reader.optionalInt('limit'),
      lockedCount: reader.optionalInt('lockedCount') ?? 0,
    );
  }
}

/// El plan de la organización de quien pregunta, ahora (`GET /billing/me`). Las fechas son `LocalDateTime` sin zona y se
/// guardan como texto: la medianoche que cierra un período decide cuál fue su último día.
class MySubscriptionModel {
  final PlanTier plan;
  final SubscriptionState state;
  final String trialEndsAt;
  final String? paidUntil;
  final String coveredUntil;
  final String graceEndsAt;
  final int daysLeft;

  /// Los límites del plan; los que no lista son ilimitados.
  final List<PlanLimitModel> limits;
  final List<PlanCapability> capabilities;

  /// Null en el plan Gratis, que no se paga.
  final PlanPriceModel? price;

  /// Cómo pagar al propietario a mano (cuenta, contacto…), tal como él lo escribió; null si no puso nada.
  final String? paymentInstructions;
  final List<PlanUsageModel> usage;

  /// Quien pregunta es un administrador fuera del límite del plan: solo puede leer.
  final bool callerLocked;

  const MySubscriptionModel({
    required this.plan,
    required this.state,
    required this.trialEndsAt,
    this.paidUntil,
    required this.coveredUntil,
    required this.graceEndsAt,
    required this.daysLeft,
    this.limits = const [],
    this.capabilities = const [],
    this.price,
    this.paymentInstructions,
    this.usage = const [],
    this.callerLocked = false,
  });

  factory MySubscriptionModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'mi plan');
    final priceReader = reader.optionalObject('price', resource: 'precio de mi plan');
    return MySubscriptionModel(
      plan: reader.requiredPlanTier('plan'),
      state: reader.requiredSubscriptionState('state'),
      trialEndsAt: reader.requiredString('trialEndsAt'),
      paidUntil: reader.optionalString('paidUntil'),
      coveredUntil: reader.requiredString('coveredUntil'),
      graceEndsAt: reader.requiredString('graceEndsAt'),
      daysLeft: reader.requiredInt('daysLeft'),
      limits: reader.list('limits', PlanLimitModel.tryParse),
      capabilities: reader.capabilities('capabilities'),
      price: priceReader == null ? null : PlanPriceModel.fromReader(priceReader),
      paymentInstructions: _blankToNull(reader.optionalString('paymentInstructions')),
      usage: reader.list('usage', PlanUsageModel.tryParse),
      callerLocked: reader.flag('callerLocked'),
    );
  }

  int? limitOf(PlanFeature feature) {
    for (final limit in limits) {
      if (limit.feature == feature) return limit.value;
    }
    return null;
  }

  PlanUsageModel? usageOf(PlanFeature feature) {
    for (final entry in usage) {
      if (entry.feature == feature) return entry;
    }
    return null;
  }

  static String? _blankToNull(String? text) => (text == null || text.trim().isEmpty) ? null : text;
}
