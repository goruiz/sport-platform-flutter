import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/menus/data/models/menu_role_models.dart';
import 'package:sport_platform/modules/admin/role_menus/domain/menu_row.dart';

/// Qué puede hacer un rol con una opción del menú.
enum MenuAvailability {
  /// El propietario decide si el rol la ve.
  free,

  /// Una opción que el rol siempre ve y no puede perder (todo lo del rol del propietario).
  alwaysVisible,

  /// Una opción exclusiva del propietario en cualquier otro rol: no la puede tener.
  notAvailable,
}

/// Cuánto de lo que contiene un grupo ve un rol.
enum GroupSelection { none, some, all }

/// Un rol con cuántas opciones del menú ve, para elegirlo de una lista.
class RoleAccessSummary {
  final MenuRoleOption role;
  final int visibleCount;
  final int availableCount;

  const RoleAccessSummary({
    required this.role,
    required this.visibleCount,
    required this.availableCount,
  });
}

/// El rol del propietario siempre ve todo; los demás no pueden ver lo exclusivo del propietario.
MenuAvailability menuAvailabilityFor(MenuRow row, MenuRoleOption role) {
  if (role.platformOwner) return MenuAvailability.alwaysVisible;
  return row.ownerOnly ? MenuAvailability.notAvailable : MenuAvailability.free;
}

/// Si la opción entra en la lista del rol: las pantallas que puede tener y lo que el propietario siempre ve. Los demás
/// grupos no necesitan entrada propia porque se muestran mientras algo de lo que tienen dentro se ve.
bool _belongsInRoleList(MenuRow row, MenuRoleOption role) {
  final availability = menuAvailabilityFor(row, role);
  return availability == MenuAvailability.alwaysVisible ||
      (availability == MenuAvailability.free && !row.isGroup);
}

/// Las opciones que el rol ve una vez guardado: las que sus asignaciones marcan visibles, más las que siempre tiene.
Set<String> buildSavedMenuIds(
  List<MenuRow> rows,
  MenuRoleOption role,
  List<MenuRoleAssignment> assignments,
) {
  final visibleIds = {
    for (final assignment in assignments)
      if (assignment.roleId == role.id && assignment.visible == true)
        assignment.menuId,
  };
  return {
    for (final row in rows)
      if (_belongsInRoleList(row, role) &&
          (menuAvailabilityFor(row, role) == MenuAvailability.alwaysVisible ||
              visibleIds.contains(row.id)))
        row.id,
  };
}

/// Marca la opción, o la quita si ya estaba. Devuelve un conjunto nuevo: el original no se toca.
Set<String> toggleMenuId(Set<String> selectedIds, String menuId) {
  final next = {...selectedIds};
  if (!next.remove(menuId)) next.add(menuId);
  return next;
}

/// Las pantallas de un grupo, a cualquier profundidad, que el rol puede tener (incluidas las que siempre tiene).
List<MenuRow> getGroupScreens(
  List<MenuRow> rows,
  MenuRoleOption role,
  String groupId,
) {
  final idsInsideGroup = {groupId};
  final screens = <MenuRow>[];
  // Las filas vienen en el orden de la lista, así que un padre siempre aparece antes de lo que cuelga de él.
  for (final row in rows) {
    final parentId = row.parentId;
    if (parentId == null || !idsInsideGroup.contains(parentId)) continue;
    idsInsideGroup.add(row.id);
    if (!row.isGroup &&
        menuAvailabilityFor(row, role) != MenuAvailability.notAvailable) {
      screens.add(row);
    }
  }
  return screens;
}

/// Las pantallas del grupo que el propietario puede encender o apagar (no las que el rol siempre tiene).
List<String> getGroupSwitchableIds(
  List<MenuRow> rows,
  MenuRoleOption role,
  String groupId,
) => [
  for (final screen in getGroupScreens(rows, role, groupId))
    if (menuAvailabilityFor(screen, role) == MenuAvailability.free) screen.id,
];

GroupSelection getGroupSelection(
  List<MenuRow> rows,
  MenuRoleOption role,
  String groupId,
  Set<String> selectedIds,
) {
  final screens = getGroupScreens(rows, role, groupId);
  final chosenCount = screens
      .where((screen) => selectedIds.contains(screen.id))
      .length;
  if (chosenCount == 0) return GroupSelection.none;
  return chosenCount == screens.length
      ? GroupSelection.all
      : GroupSelection.some;
}

/// Da al rol todo lo de un grupo que no ve, o le quita sus pantallas si ya ve alguna. No toca lo que siempre tiene.
Set<String> toggleGroupMenus(
  Set<String> selectedIds,
  List<MenuRow> rows,
  MenuRoleOption role,
  String groupId,
) {
  final switchableIds = getGroupSwitchableIds(rows, role, groupId);
  final hasSelectedScreen = switchableIds.any(selectedIds.contains);
  final next = {...selectedIds};
  hasSelectedScreen
      ? next.removeAll(switchableIds)
      : next.addAll(switchableIds);
  return next;
}

/// Todas las pantallas que el rol puede tener (y lo que siempre tiene).
Set<String> selectAllMenus(List<MenuRow> rows, MenuRoleOption role) => {
  for (final row in rows)
    if (_belongsInRoleList(row, role)) row.id,
};

/// Nada más que lo que el rol no puede perder.
Set<String> clearOptionalMenus(List<MenuRow> rows, MenuRoleOption role) => {
  for (final row in rows)
    if (menuAvailabilityFor(row, role) == MenuAvailability.alwaysVisible)
      row.id,
};

/// Las pantallas que el rol puede tener: los grupos no cuentan, solo las contienen.
int countAvailableMenus(List<MenuRow> rows, MenuRoleOption role) => rows
    .where(
      (row) =>
          !row.isGroup &&
          menuAvailabilityFor(row, role) != MenuAvailability.notAvailable,
    )
    .length;

int countSelectedScreens(List<MenuRow> rows, Set<String> selectedIds) =>
    rows.where((row) => !row.isGroup && selectedIds.contains(row.id)).length;

bool haveSameMenus(Set<String> first, Set<String> second) =>
    first.length == second.length && first.every(second.contains);

List<RoleAccessSummary> buildRoleAccessSummaries(
  List<MenuRoleOption> roles,
  List<MenuRow> rows,
  List<MenuRoleAssignment> assignments,
) => [
  for (final role in roles)
    RoleAccessSummary(
      role: role,
      visibleCount: countSelectedScreens(
        rows,
        buildSavedMenuIds(rows, role, assignments),
      ),
      availableCount: countAvailableMenus(rows, role),
    ),
];

/// Lo que el backend dice ahora que tiene un rol, en lugar de lo que la pantalla sabía de él.
List<MenuRoleAssignment> replaceRoleAssignments(
  List<MenuRoleAssignment> assignments,
  String roleId,
  List<MenuRoleAssignment> savedAssignments,
) => [
  ...assignments.where((assignment) => assignment.roleId != roleId),
  ...savedAssignments,
];

/// El rol del propietario primero (es el más alto) y los demás por nombre. Devuelve una lista nueva.
List<MenuRoleOption> sortRolesByRank(List<MenuRoleOption> roles) {
  final sorted = [...roles];
  sorted.sort((a, b) {
    if (a.platformOwner != b.platformOwner) return a.platformOwner ? -1 : 1;
    return foldForComparison(a.name).compareTo(foldForComparison(b.name));
  });
  return sorted;
}

/// Una línea de la lista de un rol, lista para pintar: qué estado tiene y por qué está bloqueada, si lo está.
class RoleMenuEntry {
  final MenuRow row;
  final MenuAvailability availability;

  /// Lo que el rol ve de la opción: una pantalla es todo o nada; un grupo, ninguna, algunas o todas sus pantallas.
  final GroupSelection selection;
  final bool isLocked;

  /// La clave del texto de por qué no se puede cambiar; null si se puede.
  final String? lockHintKey;

  const RoleMenuEntry({
    required this.row,
    required this.availability,
    required this.selection,
    required this.isLocked,
    this.lockHintKey,
  });
}

/// Las líneas de la lista de un rol según lo que tiene marcado ahora (guardado o no).
List<RoleMenuEntry> buildRoleMenuEntries(
  List<MenuRow> rows,
  MenuRoleOption role,
  Set<String> selectedIds,
) {
  return [
    for (final row in rows)
      () {
        final availability = menuAvailabilityFor(row, role);
        final hasSwitchableScreens =
            row.isGroup && getGroupSwitchableIds(rows, role, row.id).isNotEmpty;
        final selection = _selectionOf(
          row,
          availability,
          rows,
          role,
          selectedIds,
        );
        return RoleMenuEntry(
          row: row,
          availability: availability,
          selection: selection,
          isLocked: row.isGroup
              ? !hasSwitchableScreens
              : availability != MenuAvailability.free,
          lockHintKey: _lockHintKeyFor(
            availability,
            isGroup: row.isGroup,
            hasSwitchableScreens: hasSwitchableScreens,
          ),
        );
      }(),
  ];
}

GroupSelection _selectionOf(
  MenuRow row,
  MenuAvailability availability,
  List<MenuRow> rows,
  MenuRoleOption role,
  Set<String> selectedIds,
) {
  if (row.isGroup) {
    return availability == MenuAvailability.alwaysVisible
        ? GroupSelection.all
        : getGroupSelection(rows, role, row.id, selectedIds);
  }
  final isOn =
      availability != MenuAvailability.notAvailable &&
      selectedIds.contains(row.id);
  return isOn ? GroupSelection.all : GroupSelection.none;
}

String? _lockHintKeyFor(
  MenuAvailability availability, {
  required bool isGroup,
  required bool hasSwitchableScreens,
}) {
  return switch (availability) {
    MenuAvailability.alwaysVisible =>
      LocaleKeys.admin_roles_menu_editor_always_visible,
    MenuAvailability.notAvailable =>
      LocaleKeys.admin_roles_menu_editor_not_available,
    MenuAvailability.free =>
      isGroup && !hasSwitchableScreens
          ? LocaleKeys.admin_roles_menu_editor_group_nothing_to_switch
          : null,
  };
}
