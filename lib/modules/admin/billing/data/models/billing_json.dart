import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_capability.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_tier.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_state.dart';

/// Lecturas de los valores propios de planes y pagos. Un plan o un estado que esta versión no conoce no se inventa: es un
/// contrato roto, igual que un campo que falta.
extension BillingJsonReader on JsonReader {
  PlanTier requiredPlanTier(String field) {
    final code = requiredString(field);
    return PlanTier.fromApi(code) ?? (throw _unknownValue(field, code));
  }

  /// Null si el campo falta o trae un plan que esta versión no conoce (un pago anterior a los planes no lo trae).
  PlanTier? optionalPlanTier(String field) => PlanTier.fromApi(optionalString(field));

  SubscriptionState requiredSubscriptionState(String field) {
    final code = requiredString(field);
    return SubscriptionState.fromApi(code) ?? (throw _unknownValue(field, code));
  }

  /// Lo que incluye un plan; una capacidad que esta versión no conoce se descarta.
  List<PlanCapability> capabilities(String field) =>
      stringList(field).map(PlanCapability.fromApi).whereType<PlanCapability>().toList();

  MalformedResponseException _unknownValue(String field, String code) =>
      MalformedResponseException(resource: resource, field: field, problem: 'trae un valor desconocido: «$code»');
}
