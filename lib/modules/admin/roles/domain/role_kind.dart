import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Qué clase de rol es. La plataforma necesita que existan dos (el del propietario y el administrador de los clientes), así
/// que la app nunca ofrece eliminarlos; los demás son los que creó el propietario.
enum RoleKind {
  platformOwner(LocaleKeys.admin_roles_kinds_platform_owner, StatusTone.ok),
  administrator(LocaleKeys.admin_roles_kinds_administrator, StatusTone.info),
  custom(null, null);

  const RoleKind(this.badgeKey, this.badgeTone);

  /// La insignia de un rol de la plataforma; uno propio no lleva ninguna.
  final String? badgeKey;
  final StatusTone? badgeTone;

  /// Solo se pueden eliminar los roles que creó el propietario.
  bool get canBeDeleted => this == RoleKind.custom;
}
