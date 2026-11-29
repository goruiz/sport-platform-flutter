import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/routes/app_route_factory.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/home/data/datasource/menu_service.dart';
import 'package:sport_platform/modules/home/presentation/widgets/home_tab.dart';
import 'package:sport_platform/modules/players/presentation/providers/invitations_notifier.dart';
import 'package:sport_platform/modules/users/presentation/providers/email_verification_notifier.dart';
import 'package:sport_platform/shared/widgets/app_bottom_bar.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';

/// La pantalla principal: el cuerpo de la pestaña elegida y la barra inferior con las pantallas que el backend marca para
/// ella (Inicio, Partidos, Torneos, Equipo y Perfil). La primera pestaña es siempre el Inicio. Cada pestaña trae su propia
/// cabecera: ninguna barra superior se comparte.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  List<MenuItemModel> _navItems = [];
  List<MenuItemModel> _menuItems = [];
  bool _isLoadingMenu = true;
  bool _menuError = false;

  final _menuService = MenuService();

  @override
  void initState() {
    super.initState();
    _loadMenu();
    // La campana y la tira de invitaciones del inicio leen este mismo estado.
    getIt<InvitationsNotifier>().load();
    // El aviso de «confirma tu correo» solo sale si el backend dice que aún no lo está.
    getIt<EmailVerificationNotifier>().load();
  }

  Future<void> _loadMenu() async {
    setState(() {
      _isLoadingMenu = true;
      _menuError = false;
    });
    try {
      final result = await _menuService.getMenu();
      if (!mounted) return;
      setState(() {
        _navItems = result.navItems;
        _menuItems = result.menuItems;
      });
    } catch (error, stackTrace) {
      AppLogger.error('_HomePageState._loadMenu', error, stackTrace);
      if (!mounted) return;
      setState(() => _menuError = true);
    } finally {
      if (mounted) setState(() => _isLoadingMenu = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: _buildTabBody(),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildTabBody() {
    if (_navItems.isEmpty && _isLoadingMenu) return const Center(child: CircularProgressIndicator());
    if (_navItems.isEmpty && _menuError) {
      return ErrorRetry(message: LocaleKeys.home_menu_error.tr(), onRetry: _loadMenu);
    }
    if (_navItems.isEmpty) return const SizedBox.shrink();
    final safeIndex = _currentIndex.clamp(0, _navItems.length - 1);
    // El índice 0 es siempre el Inicio, aunque la URL de la primera opción apunte a otra cosa.
    if (safeIndex == 0) {
      return HomeTab(
        menuItems: _menuItems,
        isLoadingMenu: _isLoadingMenu,
        menuError: _menuError,
        onRetryMenu: _loadMenu,
        onNavigate: _navigateToUrl,
      );
    }
    return AppRouteFactory.tabForItem(_navItems[safeIndex]);
  }

  void _navigateToUrl(String url) {
    final item = _findMenuItem([..._navItems, ..._menuItems], url);
    if (item != null && mounted) AppRouteFactory.navigateTo(context, item);
  }

  MenuItemModel? _findMenuItem(List<MenuItemModel> items, String url) {
    for (final item in items) {
      if (item.url == url) return item;
      final nested = _findMenuItem(item.children, url);
      if (nested != null) return nested;
    }
    return null;
  }

  /// Con menos de dos destinos no hay entre qué elegir y la barra no se dibuja.
  Widget _buildBottomBar() {
    if (_navItems.length < 2) return const SizedBox.shrink();
    return AppBottomBar(
      selectedIndex: _currentIndex.clamp(0, _navItems.length - 1),
      onSelected: (index) => setState(() => _currentIndex = index),
      items: [
        for (final item in _navItems)
          AppBottomBarItem(
            label: item.localizedName,
            icon: MenuItemModel.iconOutlinedFromString(item.icon),
            selectedIcon: MenuItemModel.iconFromString(item.icon),
          ),
      ],
    );
  }
}
