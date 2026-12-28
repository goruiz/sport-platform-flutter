import 'package:de_rebote/core/network/json_reader.dart';
import 'package:de_rebote/modules/admin/billing/data/models/billing_json.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_state.dart';

/// Una fila del resumen del propietario (`GET /billing/organizations`): el plan de una organización y hasta cuándo lo tiene.
/// Las fechas son `LocalDateTime` sin zona, guardadas como texto (ver `getLastCoveredDay`).
class OrganizationSubscriptionModel {
  final String organizationId;
  final String organizationName;
  final PlanTier plan;
  final SubscriptionState state;
  final String trialEndsAt;
  final String? paidUntil;
  final String coveredUntil;
  final String graceEndsAt;

  /// La nota con que el propietario fijó el plan a mano; null si nada está forzado.
  final String? overrideNote;
  final DateTime? lastPaidAt;

  /// Los equipos acordados en el plan «A medida»; null en cualquier otro.
  final int? customTeamLimit;

  const OrganizationSubscriptionModel({
    required this.organizationId,
    required this.organizationName,
    required this.plan,
    required this.state,
    required this.trialEndsAt,
    this.paidUntil,
    required this.coveredUntil,
    required this.graceEndsAt,
    this.overrideNote,
    this.lastPaidAt,
    this.customTeamLimit,
  });

  factory OrganizationSubscriptionModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'suscripción de una organización');
    return OrganizationSubscriptionModel(
      organizationId: reader.requiredString('organizationId'),
      organizationName: reader.requiredString('organizationName'),
      plan: reader.requiredPlanTier('plan'),
      state: reader.requiredSubscriptionState('state'),
      trialEndsAt: reader.requiredString('trialEndsAt'),
      paidUntil: reader.optionalString('paidUntil'),
      coveredUntil: reader.requiredString('coveredUntil'),
      graceEndsAt: reader.requiredString('graceEndsAt'),
      overrideNote: reader.optionalString('overrideNote'),
      lastPaidAt: reader.optionalDateTime('lastPaidAt'),
      customTeamLimit: reader.optionalInt('customTeamLimit'),
    );
  }
}
