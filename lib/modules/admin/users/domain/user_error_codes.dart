import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los motivos con que el backend rechaza suspender o reactivar una cuenta (`AccountSuspensionError`): el texto es
/// nuestro, el código es suyo.
enum AccountSuspensionErrorCode {
  cannotSuspendYourself('CANNOT_SUSPEND_YOURSELF', LocaleKeys.admin_users_suspension_cannot_suspend_yourself),
  platformOwnerProtected('PLATFORM_OWNER_PROTECTED', LocaleKeys.admin_users_suspension_platform_owner_protected);

  const AccountSuspensionErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}
