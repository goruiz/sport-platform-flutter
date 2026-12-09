import 'package:flutter/material.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/modules/placeholder_tab.dart';
import 'package:sport_platform/core/services/user_session.dart';

/// Qué pantalla abre cada `url` del menú del backend.
///
/// Hay dos juegos de pantallas porque el backend entrega a cada rol su propio menú y varias `url` se repiten entre ellos
/// (`/events`, `/teams`, `/matches`…): la del jugador es de consulta y la del administrador es de gestión. Cuál se usa lo
/// decide la sesión, nunca la pantalla.
class ModuleRegistry {
  ModuleRegistry._();

  static final Map<String, Widget Function(MenuItemModel)> _playerBuilders = {};
  static final Map<String, Widget Function(MenuItemModel)> _adminBuilders = {};
  static final Map<String, Widget Function(MenuItemModel)> _ownerBuilders = {};

  /// Registers a widget builder for a given URL path, for players.
  /// Call this once per module from modules_setup.dart.
  static void register(String url, Widget Function(MenuItemModel) builder) {
    _playerBuilders[_normalize(url)] = builder;
  }

  /// Igual que [register], pero para la cuenta de un administrador o del propietario de la plataforma.
  static void registerAdmin(
    String url,
    Widget Function(MenuItemModel) builder,
  ) {
    _adminBuilders[_normalize(url)] = builder;
  }

  /// Igual que [registerAdmin], pero para pantallas exclusivas del propietario de la plataforma.
  static void registerPlatformOwner(
    String url,
    Widget Function(MenuItemModel) builder,
  ) {
    _ownerBuilders[_normalize(url)] = builder;
  }

  /// Returns the scaffold-free content widget for use inside the bottom nav body.
  /// Falls back to PlaceholderTab for unregistered URLs.
  static Widget buildTab(MenuItemModel item) {
    final builder = _builderFor(item);
    return builder?.call(item) ?? PlaceholderTab(item: item);
  }

  /// Returns the full page widget for push navigation.
  /// Falls back to a generic scaffold page for unregistered URLs.
  static Widget buildPage(MenuItemModel item) {
    final builder = _builderFor(item);
    if (builder != null) return builder(item);
    return _GenericModulePage(item: item);
  }

  static Widget Function(MenuItemModel)? _builderFor(MenuItemModel item) {
    final user = UserSession.current;
    final path = _normalize(item.url);
    if (user?.isPlatformOwner == true) {
      return _ownerBuilders[path] ?? _adminBuilders[path];
    }
    if (user?.isAdmin == true) {
      return _adminBuilders[path];
    }
    return _playerBuilders[path];
  }

  static String _normalize(String? url) {
    if (url == null || url.isEmpty) return '';
    final s = url.trim().toLowerCase();
    return s.startsWith('/') ? s : '/$s';
  }
}

class _GenericModulePage extends StatelessWidget {
  final MenuItemModel item;
  const _GenericModulePage({required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(item.localizedName)),
      body: PlaceholderTab(item: item),
    );
  }
}
