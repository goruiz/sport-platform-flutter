import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/routes/app_pages.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/modules/menu_item_model.dart';
import 'package:de_rebote/core/modules/module_urls.dart';
import 'package:de_rebote/core/routes/app_route_factory.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/modules/admin/billing/presentation/widgets/plan_notice_banner.dart';
import 'package:de_rebote/modules/admin/home/data/admin_dashboard_service.dart';
import 'package:de_rebote/modules/admin/home/domain/admin_quick_access.dart';
import 'package:de_rebote/modules/admin/home/presentation/pages/admin_dashboard_page.dart';
import 'package:de_rebote/modules/admin/home/presentation/widgets/admin_drawer.dart';
import 'package:de_rebote/modules/users/presentation/pages/change_password_page.dart';
import 'package:de_rebote/shared/widgets/app_bottom_bar.dart';
import 'package:de_rebote/shared/widgets/brand_header.dart';
import 'package:de_rebote/shared/widgets/hero_icon_button.dart';
import 'package:de_rebote/shared/widgets/language_sheet.dart';
import 'package:de_rebote/shared/widgets/logout_flow.dart';
import 'package:de_rebote/shared/widgets/theme_toggle_button.dart';

/// El inicio de quien administra: el dashboard con una barra superior y, a la izquierda, el menú lateral con las pantallas
/// de gestión que el backend le da. El dashboard no depende del menú: se ve aunque el menú todavía cargue o falle.
class AdminHomeTab extends StatefulWidget {
  final List<MenuItemModel> menuItems;
  final bool isLoadingMenu;
  final bool menuError;
  final VoidCallback onRetryMenu;

  /// De dónde se leen los datos del dashboard; por defecto el backend. Solo se cambia en las pruebas.
  final AdminDashboardService? dashboardService;

  const AdminHomeTab({
    super.key,
    required this.menuItems,
    required this.isLoadingMenu,
    required this.menuError,
    required this.onRetryMenu,
    this.dashboardService,
  });

  @override
  State<AdminHomeTab> createState() => _AdminHomeTabState();
}

class _AdminHomeTabState extends State<AdminHomeTab> {
  static const int _homeIndex = 0;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      key: _scaffoldKey,
      drawer: AdminDrawer(
        menuItems: widget.menuItems,
        isLoadingMenu: widget.isLoadingMenu,
        menuError: widget.menuError,
        onRetryMenu: widget.onRetryMenu,
        onOpenScreen: _openScreen,
        onChangeLanguage: () => _closeMenuThen(() => showLanguageSheet(context)),
        onChangePassword: () => _closeMenuThen(_openChangePassword),
        onOpenPrivacy: () => _closeMenuThen(_openPrivacy),
        onLogOut: () => _closeMenuThen(() => confirmAndLogOut(context)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AdminTopBar(onOpenMenu: _openMenu),
          const PlanNoticeBanner(),
          Expanded(child: AdminDashboardPage(embedded: true, service: widget.dashboardService)),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  void _openMenu() => _scaffoldKey.currentState?.openDrawer();

  void _openPrivacy() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AppPages.privacyPolicy()));

  /// Inicio (donde ya se está), las pantallas de acceso rápido que el rol tiene y, al final, el botón que abre el menú
  /// lateral. Las del medio abren su pantalla encima del dashboard, así que el botón de volver siempre regresa a él.
  Widget _buildBottomBar() {
    final quickAccess = buildAdminQuickAccess(widget.menuItems);
    final menuIndex = quickAccess.length + 1;
    return AppBottomBar(
      selectedIndex: _homeIndex,
      onSelected: (index) {
        if (index == menuIndex) return _openMenu();
        if (index != _homeIndex) AppRouteFactory.navigateTo(context, quickAccess[index - 1]);
      },
      items: [
        AppBottomBarItem(label: LocaleKeys.admin_home_tab_home.tr(), icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard),
        for (final screen in quickAccess)
          AppBottomBarItem(
            label: screen.localizedName,
            icon: MenuItemModel.iconOutlinedFromString(screen.icon),
            selectedIcon: MenuItemModel.iconFromString(screen.icon),
          ),
        AppBottomBarItem(label: LocaleKeys.admin_home_tab_menu.tr(), icon: Icons.menu, selectedIcon: Icons.menu_open),
      ],
    );
  }

  /// Cierra el menú y luego hace [action] con el contexto de esta pantalla, que sigue vivo cuando el menú ya no existe.
  void _closeMenuThen(VoidCallback action) {
    _scaffoldKey.currentState?.closeDrawer();
    action();
  }

  void _openScreen(MenuItemModel screen) {
    _closeMenuThen(() {
      // El dashboard es esta misma pantalla: no se apila otra encima.
      if (screen.url?.trim().toLowerCase() == ModuleUrls.dashboard) return;
      AppRouteFactory.navigateTo(context, screen);
    });
  }

  void _openChangePassword() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChangePasswordPage()));
  }
}

/// La barra de arriba: el botón que abre el menú, el nombre de la pantalla y el cambio de tema.
class _AdminTopBar extends StatelessWidget {
  final VoidCallback onOpenMenu;

  const _AdminTopBar({required this.onOpenMenu});

  @override
  Widget build(BuildContext context) {
    return BrandHeader(
      variant: BrandHeaderVariant.bar,
      child: Row(
        children: [
          HeroIconButton(icon: Icons.menu, semanticLabel: LocaleKeys.admin_home_open_menu.tr(), onTap: onOpenMenu),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              LocaleKeys.admin_dashboard_title.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sectionTitle,
            ),
          ),
          const ThemeToggleButton(),
        ],
      ),
    );
  }
}
