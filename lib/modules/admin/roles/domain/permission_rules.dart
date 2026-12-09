import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/roles/data/models/permission_model.dart';
import 'package:sport_platform/modules/admin/roles/domain/role_limits.dart';

/// Qué le pasa al nombre de un permiso antes de enviarlo. Uno en blanco no tiene texto: el botón solo espera a que se
/// escriba algo.
enum PermissionNameProblem {
  blank(null),
  tooLong(LocaleKeys.admin_roles_permissions_validation_too_long),
  duplicate(LocaleKeys.admin_roles_permissions_validation_duplicate);

  const PermissionNameProblem(this.translationKey);

  final String? translationKey;
}

/// Los permisos de un rol, por nombre sin importar tildes ni mayúsculas. Devuelve una lista nueva.
List<PermissionModel> listPermissionsOfRole(List<PermissionModel> permissions, String roleId) {
  final ofRole = permissions.where((permission) => permission.roleId == roleId).toList();
  ofRole.sort((a, b) => foldForComparison(a.name).compareTo(foldForComparison(b.name)));
  return ofRole;
}

/// El permiso del rol que ya tiene ese nombre (sin importar mayúsculas ni espacios en los extremos), o null.
/// [ignoredId] es el permiso que se está renombrando: conservar su propio nombre no es repetirlo.
PermissionModel? findPermissionNamed(String name, List<PermissionModel> permissionsOfRole, {String? ignoredId}) {
  final wanted = name.trim().toLowerCase();
  for (final permission in permissionsOfRole) {
    if (permission.id != ignoredId && permission.name.trim().toLowerCase() == wanted) return permission;
  }
  return null;
}

/// Qué tiene mal el nombre de un permiso, o null si se puede enviar: debe decir algo, caber en el límite del backend y no
/// repetir uno que el rol ya tiene.
PermissionNameProblem? findPermissionNameProblem(String name, List<PermissionModel> permissionsOfRole, {String? ignoredId}) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return PermissionNameProblem.blank;
  if (trimmed.length > RoleLimits.permissionNameMaxLength) return PermissionNameProblem.tooLong;
  return findPermissionNamed(trimmed, permissionsOfRole, ignoredId: ignoredId) != null ? PermissionNameProblem.duplicate : null;
}
