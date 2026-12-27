import 'package:de_rebote/core/constants/locale_keys.g.dart';

/// Los apartados de la política de privacidad, en el orden en que se leen. El panel web tiene los mismos y con el mismo
/// texto (`privacy.sections.*`): si uno cambia, cambia el otro.
enum PrivacySection {
  acceptance(LocaleKeys.privacy_sections_acceptance_title, LocaleKeys.privacy_sections_acceptance_body),
  data(LocaleKeys.privacy_sections_data_title, LocaleKeys.privacy_sections_data_body),
  usage(LocaleKeys.privacy_sections_usage_title, LocaleKeys.privacy_sections_usage_body),
  sharing(LocaleKeys.privacy_sections_sharing_title, LocaleKeys.privacy_sections_sharing_body),
  deletion(LocaleKeys.privacy_sections_deletion_title, LocaleKeys.privacy_sections_deletion_body),
  rights(LocaleKeys.privacy_sections_rights_title, LocaleKeys.privacy_sections_rights_body),
  security(LocaleKeys.privacy_sections_security_title, LocaleKeys.privacy_sections_security_body),
  minors(LocaleKeys.privacy_sections_minors_title, LocaleKeys.privacy_sections_minors_body),
  conduct(LocaleKeys.privacy_sections_conduct_title, LocaleKeys.privacy_sections_conduct_body),
  organizers(LocaleKeys.privacy_sections_organizers_title, LocaleKeys.privacy_sections_organizers_body),
  liability(LocaleKeys.privacy_sections_liability_title, LocaleKeys.privacy_sections_liability_body),
  indemnity(LocaleKeys.privacy_sections_indemnity_title, LocaleKeys.privacy_sections_indemnity_body),
  service(LocaleKeys.privacy_sections_service_title, LocaleKeys.privacy_sections_service_body),
  law(LocaleKeys.privacy_sections_law_title, LocaleKeys.privacy_sections_law_body),
  changes(LocaleKeys.privacy_sections_changes_title, LocaleKeys.privacy_sections_changes_body);

  const PrivacySection(this.titleKey, this.bodyKey);

  final String titleKey;

  /// Lleva `{owner}` y `{email}` donde se nombra al responsable.
  final String bodyKey;
}
