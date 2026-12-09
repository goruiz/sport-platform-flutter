import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/modules/module_urls.dart';

/// Las pantallas que la barra inferior del administrador abre de un toque, en este orden: lo que más se gestiona día a día.
/// Cambiar qué va en la barra es cambiar esta lista.
const List<String> adminQuickAccessUrls = [ModuleUrls.events, ModuleUrls.users];

/// De [menu] (el árbol completo del backend, con sus grupos) las pantallas de acceso rápido que el rol realmente tiene,
/// en el orden de [adminQuickAccessUrls]. Una que el rol no recibe no se inventa: simplemente no sale en la barra.
List<MenuItemModel> buildAdminQuickAccess(List<MenuItemModel> menu) {
  final byUrl = <String, MenuItemModel>{};
  void collect(List<MenuItemModel> items) {
    for (final item in items) {
      final url = item.url?.trim().toLowerCase();
      if (url != null && url.isNotEmpty) byUrl.putIfAbsent(url, () => item);
      collect(item.children);
    }
  }

  collect(menu);
  return [
    for (final url in adminQuickAccessUrls)
      if (byUrl[url] != null) byUrl[url]!,
  ];
}
