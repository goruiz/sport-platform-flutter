import 'package:de_rebote/core/constants/locale_keys.g.dart';

/// Los límites que puede tener un plan: la lista de la que el propietario elige al editarlo (`PlanFeature` del backend).
/// Un plan tiene un límite cuando guarda un valor para él y no lo tiene (sin límite) cuando no. Uno nuevo es un valor aquí,
/// en el enum del backend y en su texto.
enum PlanFeature {
  /// El total de equipos activos de la organización.
  maxTeams('MAX_TEAMS', LocaleKeys.admin_billing_plan_features_max_teams),
  maxActiveEvents('MAX_ACTIVE_EVENTS', LocaleKeys.admin_billing_plan_features_max_active_events),
  maxTeamsPerEvent('MAX_TEAMS_PER_EVENT', LocaleKeys.admin_billing_plan_features_max_teams_per_event),
  maxSportComplexes('MAX_SPORT_COMPLEXES', LocaleKeys.admin_billing_plan_features_max_sport_complexes),
  maxAdministrators('MAX_ADMINISTRATORS', LocaleKeys.admin_billing_plan_features_max_administrators);

  const PlanFeature(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;

  /// Null si el backend manda un límite que esta versión no conoce.
  static PlanFeature? fromApi(String? code) {
    for (final feature in values) {
      if (feature.apiCode == code) return feature;
    }
    return null;
  }
}

/// Lo más que puede valer un límite (repite `MAX_LIMIT_VALUE` del backend).
const int maxPlanLimitValue = 100000;

/// Lo que vale un límite recién activado: lo mínimo que acepta el backend.
const int defaultPlanLimitValue = 1;
