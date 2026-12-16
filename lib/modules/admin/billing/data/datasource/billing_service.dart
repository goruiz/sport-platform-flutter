import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/billing/data/models/my_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/payment_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/billing_requests.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_tier.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';

/// Planes y pagos. Las llamadas del organizador (`/me`, `/plans`, `/me/payments`) piden una organización; las del propietario
/// (organizaciones, pagos de todos, activar un plan y los otros dos cambios a mano, editar un plan) son solo suyas: el backend
/// responde 403 a cualquier otro. Los pagos se cobran a mano (transferencia o efectivo), así que no hay un cobro en línea.
class BillingService {
  final DioClient _client;

  BillingService({DioClient? client}) : _client = client ?? DioClient();

  Future<MySubscriptionModel> getMySubscription() async {
    final response = await _client.get(ApiEndpoints.billingMe);
    return MySubscriptionModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Lo que incluye y cuesta cada plan.
  Future<PlansCatalogModel> getPlansCatalog() async {
    final response = await _client.get(ApiEndpoints.billingPlans);
    return PlansCatalogModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// El propietario edita un plan: lo que muestra, lo que cuesta y sus límites. Responde con el plan como quedó.
  Future<PlanOfferModel> updatePlan(PlanTier plan, PlanUpdateRequest request) async {
    final response = await _client.put(ApiEndpoints.billingPlan(plan.apiCode), data: request.toJson());
    return PlanOfferModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<PageResult<PaymentModel>> getMyPayments({required int page, required int size}) =>
      _getPaymentsPage(ApiEndpoints.billingMyPayments, {'page': page, 'size': size});

  Future<List<OrganizationSubscriptionModel>> getOrganizationSubscriptions() async {
    final response = await _client.get(ApiEndpoints.billingOrganizations);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(OrganizationSubscriptionModel.fromJson).toList();
  }

  /// Los pagos de todas las organizaciones, el más reciente primero; sin [organizationId] no se acota la lista.
  Future<PageResult<PaymentModel>> getPayments({required int page, required int size, String? organizationId}) =>
      _getPaymentsPage(ApiEndpoints.billingPayments, {'page': page, 'size': size, 'organizationId': ?organizationId});

  /// Fija el plan de una organización a mano (hoy solo «Pasar a Gratis»). Responde con la organización como quedó.
  Future<OrganizationSubscriptionModel> setFreeByHand(String organizationId, String note) async {
    final response = await _client.put(
      ApiEndpoints.billingAccessOverride(organizationId),
      data: {'mode': _forceFreeMode, 'note': note},
    );
    return OrganizationSubscriptionModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Activa un plan de pago hasta un día elegido (un pago recibido a mano o una cortesía).
  Future<OrganizationSubscriptionModel> registerManualPayment(String organizationId, ManualPaymentRequest request) async {
    final response = await _client.post(ApiEndpoints.billingManualPayments(organizationId), data: request.toJson());
    return OrganizationSubscriptionModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<OrganizationSubscriptionModel> adjustCoverage(String organizationId, CoverageAdjustmentRequest request) async {
    final response = await _client.post(ApiEndpoints.billingCoverageAdjustments(organizationId), data: request.toJson());
    return OrganizationSubscriptionModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<PageResult<PaymentModel>> _getPaymentsPage(String path, Map<String, dynamic> query) async {
    final response = await _client.get(path, queryParams: query);
    return PageResult.fromJson(ResponseParser.toMap(response.data), PaymentModel.fromJson, resource: 'pagos');
  }

  /// El modo de `AccessOverride` que fuerza Gratis (ver `AccessOverride` del backend).
  static const String _forceFreeMode = 'FORCE_FREE';
}
