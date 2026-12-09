import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza un cambio del menú de un rol (`RolesMenuError`): el texto es nuestro.
enum RoleMenusErrorCode {
  ownerOnlyMenu('OWNER_ONLY_MENU', LocaleKeys.admin_role_menus_errors_owner_only_menu),
  ownerMenuRequired('OWNER_MENU_REQUIRED', LocaleKeys.admin_role_menus_errors_owner_menu_required);

  const RoleMenusErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}
