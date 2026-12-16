import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/billing/data/models/billing_json.dart';
import 'package:sport_platform/modules/admin/billing/domain/payment_method.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_tier.dart';

/// Un pago de una organización: el que registró el propietario a mano (transferencia, efectivo o cortesía).
class PaymentModel {
  final String id;

  /// Solo lo trae el propietario, que lee los pagos de todas las organizaciones.
  final String? organizationName;
  final int amountCents;
  final String currency;
  final int periodDays;

  /// Cómo se pagó, tal como lo mandó el backend: [method] es null para un medio que esta versión no conoce.
  final String provider;
  final String? note;

  /// El plan que compró el pago; null en un pago anterior a los planes.
  final PlanTier? plan;
  final DateTime? paidAt;
  final DateTime createdAt;

  const PaymentModel({
    required this.id,
    this.organizationName,
    required this.amountCents,
    required this.currency,
    required this.periodDays,
    required this.provider,
    this.note,
    this.plan,
    this.paidAt,
    required this.createdAt,
  });

  PaymentProvider? get method => PaymentProvider.fromApi(provider);

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'pago');
    return PaymentModel(
      id: reader.requiredString('id'),
      organizationName: reader.optionalString('organizationName'),
      amountCents: reader.requiredInt('amountCents'),
      currency: reader.requiredString('currency'),
      periodDays: reader.requiredInt('periodDays'),
      provider: reader.requiredString('provider'),
      note: reader.optionalString('note'),
      plan: reader.optionalPlanTier('plan'),
      paidAt: reader.optionalDateTime('paidAt'),
      createdAt: reader.requiredDateTime('createdAt'),
    );
  }
}
