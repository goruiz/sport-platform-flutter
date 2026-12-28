import 'package:de_rebote/core/network/json_reader.dart';
import 'package:de_rebote/modules/admin/billing/data/models/billing_json.dart';
import 'package:de_rebote/modules/admin/billing/data/models/plan_price_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_capability.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_feature.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';

/// Un límite de un plan; los que un plan no lista son ilimitados.
class PlanLimitModel {
  final PlanFeature feature;
  final int value;

  const PlanLimitModel({required this.feature, required this.value});

  /// Null si el límite es uno que esta versión no conoce.
  static PlanLimitModel? tryParse(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'límite de un plan');
    final feature = PlanFeature.fromApi(reader.optionalString('feature'));
    if (feature == null) return null;
    return PlanLimitModel(feature: feature, value: reader.requiredInt('value'));
  }
}

/// Un plan en oferta. [name] y [description] son lo que escribió el propietario (null muestra el texto por defecto);
/// [price] es null en los planes sin precio de lista (Gratis y «A medida»).
class PlanOfferModel {
  final PlanTier plan;
  final String? name;
  final String? description;
  final List<PlanLimitModel> limits;
  final List<PlanCapability> capabilities;
  final PlanPriceModel? price;

  const PlanOfferModel({
    required this.plan,
    this.name,
    this.description,
    this.limits = const [],
    this.capabilities = const [],
    this.price,
  });

  factory PlanOfferModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'plan');
    final priceReader = reader.optionalObject('price', resource: 'precio de un plan');
    return PlanOfferModel(
      plan: reader.requiredPlanTier('plan'),
      name: reader.optionalString('name'),
      description: reader.optionalString('description'),
      limits: reader.list('limits', PlanLimitModel.tryParse),
      capabilities: reader.capabilities('capabilities'),
      price: priceReader == null ? null : PlanPriceModel.fromReader(priceReader),
    );
  }

  /// El valor del límite; null si el plan no lo tiene (sin límite).
  int? limitOf(PlanFeature feature) {
    for (final limit in limits) {
      if (limit.feature == feature) return limit.value;
    }
    return null;
  }
}

/// Los planes en oferta y las reglas que los rodean (`GET /billing/plans`).
class PlansCatalogModel {
  final int trialMonths;
  final int graceDays;
  final List<PlanOfferModel> plans;

  const PlansCatalogModel({required this.trialMonths, required this.graceDays, required this.plans});

  factory PlansCatalogModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'planes');
    return PlansCatalogModel(
      trialMonths: reader.requiredInt('trialMonths'),
      graceDays: reader.requiredInt('graceDays'),
      plans: reader.list('plans', PlanOfferModel.fromJson),
    );
  }

  /// El catálogo con [updated] en el lugar de su plan.
  PlansCatalogModel replacing(PlanOfferModel updated) => PlansCatalogModel(
    trialMonths: trialMonths,
    graceDays: graceDays,
    plans: [for (final offer in plans) offer.plan == updated.plan ? updated : offer],
  );

  PlanOfferModel? offerOf(PlanTier plan) {
    for (final offer in plans) {
      if (offer.plan == plan) return offer;
    }
    return null;
  }
}
