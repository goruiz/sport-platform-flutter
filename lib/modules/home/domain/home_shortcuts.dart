import 'package:sport_platform/core/modules/menu_item_model.dart';

/// De dónde sale un atajo del Inicio: una pantalla que el menú del backend le da al rol, o una de las dos acciones propias
/// de la app (las invitaciones y unirse con un código).
enum HomeShortcutKind { menuItem, invitations, joinWithCode }

/// Un atajo del Inicio: [item] solo está en los que vienen del menú.
class HomeShortcut {
  final HomeShortcutKind kind;
  final MenuItemModel? item;

  const HomeShortcut.menuItem(MenuItemModel this.item) : kind = HomeShortcutKind.menuItem;
  const HomeShortcut.invitations() : kind = HomeShortcutKind.invitations, item = null;
  const HomeShortcut.joinWithCode() : kind = HomeShortcutKind.joinWithCode, item = null;
}

/// Los atajos que caben a la vista y si hay más (los demás van en la hoja «Más», que los lista todos).
class HomeShortcutLayout {
  final List<HomeShortcut> tiles;
  final List<HomeShortcut> all;
  final bool hasMore;

  const HomeShortcutLayout({required this.tiles, required this.all, required this.hasMore});
}

/// Cuántos atajos caben en una fila del Inicio.
const int homeShortcutTilesPerRow = 4;

/// Los atajos del Inicio: las pantallas del menú (las de un grupo salen sueltas, sin su grupo; las que ya están en la barra
/// inferior no llegan aquí) y después las acciones de la app. «Unirme con un código» solo se ofrece a quien aún no tiene
/// equipo. Una opción del menú sin dirección (un grupo vacío) no es un atajo.
List<HomeShortcut> buildHomeShortcuts(List<MenuItemModel> menuItems, {required bool canJoinWithCode}) {
  final shortcuts = <HomeShortcut>[];

  void addScreens(List<MenuItemModel> items) {
    for (final item in items) {
      if (item.hasChildren) {
        addScreens(item.children);
      } else if (item.url != null && item.url!.isNotEmpty) {
        shortcuts.add(HomeShortcut.menuItem(item));
      }
    }
  }

  addScreens(menuItems);
  shortcuts.add(const HomeShortcut.invitations());
  if (canJoinWithCode) shortcuts.add(const HomeShortcut.joinWithCode());
  return shortcuts;
}

/// Reparte [all] en lo que cabe en una fila: si todos caben, todos a la vista; si no, uno menos y, en su lugar, «Más».
HomeShortcutLayout layoutHomeShortcuts(List<HomeShortcut> all, {int tilesPerRow = homeShortcutTilesPerRow}) {
  if (all.length <= tilesPerRow) return HomeShortcutLayout(tiles: all, all: all, hasMore: false);
  return HomeShortcutLayout(tiles: all.take(tilesPerRow - 1).toList(), all: all, hasMore: true);
}
