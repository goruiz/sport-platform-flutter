import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/roles/data/models/permission_model.dart';
import 'package:sport_platform/modules/admin/roles/data/models/role_model.dart';
import 'package:sport_platform/modules/admin/roles/domain/role_kind.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';

/// Qué clase de rol es. El del propietario lo dice él mismo (`platformOwner`); el de los administradores de clientes es el
/// que tiene el id configurado. Los nombres son editables: nada se decide por nombre.
RoleKind roleKindOf(RoleModel role, {required String administratorRoleId}) {
  if (role.platformOwner) return RoleKind.platformOwner;
  return role.id == administratorRoleId ? RoleKind.administrator : RoleKind.custom;
}

/// Cuántos permisos tiene cada rol; un rol sin ninguno no aparece en el mapa.
Map<String, int> countPermissionsByRoleId(List<PermissionModel> permissions) {
  final counts = <String, int>{};
  for (final permission in permissions) {
    counts[permission.roleId] = (counts[permission.roleId] ?? 0) + 1;
  }
  return counts;
}

/// Los roles cuyo nombre o descripción tiene todas las palabras de [query], sin importar tildes ni mayúsculas.
List<RoleModel> filterRoles(List<RoleModel> roles, String query) {
  final words = query.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
  return roles.where((role) => words.every((word) => matchesSearch(word, [role.name, role.description]))).toList();
}

/// Los roles en el orden en que se listan: el del propietario primero (es el más alto), luego el de los administradores y
/// luego los propios por nombre. Devuelve una lista nueva.
List<RoleModel> sortRolesByRank(List<RoleModel> roles, {required String administratorRoleId}) {
  int rankOf(RoleModel role) => roleKindOf(role, administratorRoleId: administratorRoleId).index;
  final sorted = [...roles];
  sorted.sort((a, b) {
    final byRank = rankOf(a).compareTo(rankOf(b));
    return byRank != 0 ? byRank : foldForComparison(a.name).compareTo(foldForComparison(b.name));
  });
  return sorted;
}
