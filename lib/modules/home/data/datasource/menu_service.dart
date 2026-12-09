import 'dart:convert';

import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';

class MenuResult {
  final List<MenuItemModel> navItems;
  final List<MenuItemModel> menuItems;

  /// El menú completo, con las opciones de la barra inferior incluidas y sus grupos. Quien administra no usa la barra del
  /// backend (esa es del jugador) y necesita todas sus pantallas.
  final List<MenuItemModel> allItems;

  const MenuResult({
    required this.navItems,
    required this.menuItems,
    this.allItems = const [],
  });
}

class MenuService {
  final DioClient _client = DioClient();

  Future<MenuResult> getMenu() async {
    final response = await _client.get(ApiEndpoints.menuForCurrentUser);

    // Dio may return the body as a String when the server omits Content-Type: application/json
    final raw = response.data is String
        ? jsonDecode(response.data as String)
        : response.data;

    // Support both a plain list and a wrapped { "data": [...] } envelope
    final List<dynamic> data = raw is List ? raw : (raw as Map)['data'] as List<dynamic>;

    final all = data
        .map((e) => MenuItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    // The API already returns a fully nested structure: submenus are embedded
    // inside each parent's "submenus" array. MenuItemModel.fromJson handles the
    // nesting recursively, so no manual tree-building is needed here.
    final flattened = _flatten(all);
    final navItems = flattened
        .where((item) => item.isNavItem)
        .toList()
      ..sort((a, b) => a.navOrder!.compareTo(b.navOrder!));

    final menuItems = all
        .map(_withoutNavigationItems)
        .whereType<MenuItemModel>()
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    final allItems = [...all]..sort((a, b) => a.order.compareTo(b.order));

    return MenuResult(navItems: navItems, menuItems: menuItems, allItems: allItems);
  }

  static List<MenuItemModel> _flatten(List<MenuItemModel> items) => [
        for (final item in items) ...[
          item,
          ..._flatten(item.children),
        ],
      ];

  static MenuItemModel? _withoutNavigationItems(MenuItemModel item) {
    if (item.isNavItem) return null;
    if (!item.hasChildren) return item;

    final children = item.children
        .map(_withoutNavigationItems)
        .whereType<MenuItemModel>()
        .toList();
    return children.isEmpty ? null : item.copyWith(children: children);
  }
}
