import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Lo que un plan incluye o deja fuera (`PlanCapability` del backend): se marca o no, a diferencia de un límite, que lleva un
/// número.
enum PlanCapability {
  advancedFormats(
    'ADVANCED_FORMATS',
    LocaleKeys.admin_billing_plan_capabilities_advanced_formats,
    LocaleKeys.admin_billing_plan_capabilities_advanced_formats_hint,
  ),
  exportReports(
    'EXPORT_REPORTS',
    LocaleKeys.admin_billing_plan_capabilities_export_reports,
    LocaleKeys.admin_billing_plan_capabilities_export_reports_hint,
  );

  const PlanCapability(this.apiCode, this.translationKey, this.hintTranslationKey);

  final String apiCode;
  final String translationKey;

  /// Lo que permite, bajo su nombre cuando el propietario edita un plan.
  final String hintTranslationKey;

  static PlanCapability? fromApi(String? code) {
    for (final capability in values) {
      if (capability.apiCode == code) return capability;
    }
    return null;
  }
}
