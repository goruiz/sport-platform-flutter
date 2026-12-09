import 'package:sport_platform/core/modules/menu_item_model.dart';

/// Un grupo del menú con las pantallas que contiene a cualquier profundidad; [group] es null para las pantallas sueltas
/// que no están dentro de ningún grupo.
class AdminMenuSectionData {
  final MenuItemModel? group;
  final List<MenuItemModel> screens;

  const AdminMenuSectionData({required this.group, required this.screens});
}

/// Reparte el menú del backend en secciones: una por grupo de primer nivel y, primero, las pantallas sueltas (el Dashboard).
/// Las pantallas de un grupo dentro de otro grupo se aplanan en la sección del grupo de primer nivel, porque en un teléfono
/// una lista de dos niveles solo estorba.
List<AdminMenuSectionData> buildAdminMenuSections(List<MenuItemModel> menu) {
  final loose = menu.where((item) => !item.hasChildren && _hasUrl(item)).toList();
  final sections = <AdminMenuSectionData>[
    if (loose.isNotEmpty) AdminMenuSectionData(group: null, screens: loose),
  ];
  for (final group in menu.where((item) => item.hasChildren)) {
    final screens = _screensOf(group);
    if (screens.isNotEmpty) sections.add(AdminMenuSectionData(group: group, screens: screens));
  }
  return sections;
}

List<MenuItemModel> _screensOf(MenuItemModel group) => [
      for (final child in group.children)
        if (child.hasChildren) ..._screensOf(child) else if (_hasUrl(child)) child,
    ];

bool _hasUrl(MenuItemModel item) => item.url != null && item.url!.trim().isNotEmpty;
