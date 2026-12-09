import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/settings/data/models/settings_model.dart';

/// De quién son las reglas que se están editando, con el texto que lo explica: el propietario siempre edita los valores por
/// defecto, y un administrador las de su organización (que hereda hasta que guarda una vez).
enum SettingsScope {
  platformDefaults(LocaleKeys.admin_settings_scope_platform_defaults),
  organizationOwn(LocaleKeys.admin_settings_scope_organization_own),
  organizationInherited(LocaleKeys.admin_settings_scope_organization_inherited);

  const SettingsScope(this.translationKey);

  final String translationKey;
}

SettingsScope getSettingsScope(SettingsModel settings, {required bool isPlatformOwner}) {
  if (isPlatformOwner) return SettingsScope.platformDefaults;
  return settings.inheritedFromPlatform ? SettingsScope.organizationInherited : SettingsScope.organizationOwn;
}
