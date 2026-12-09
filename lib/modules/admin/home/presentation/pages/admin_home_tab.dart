import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/routes/app_route_factory.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_menu_sections.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_role_label.dart';
import 'package:sport_platform/modules/admin/home/presentation/widgets/admin_menu_section.dart';
import 'package:sport_platform/modules/users/presentation/pages/change_password_page.dart';
import 'package:sport_platform/shared/widgets/brand_header.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/hero_icon_button.dart';
import 'package:sport_platform/shared/widgets/language_sheet.dart';
import 'package:sport_platform/shared/widgets/logout_flow.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';
import 'package:sport_platform/shared/widgets/theme_toggle_button.dart';

/// El inicio de quien administra: su nombre y rol sobre la cabecera verde y, debajo, las pantallas de gestión que el backend
/// le da, agrupadas como en el menú del panel. Idioma, contraseña y cerrar sesión están en el menú «⋮» de la cabecera.
class AdminHomeTab extends StatelessWidget {
  static const double _nameSize = 34;

  final List<MenuItemModel> menuItems;
  final bool isLoadingMenu;
  final bool menuError;
  final VoidCallback onRetryMenu;

  const AdminHomeTab({
    super.key,
    required this.menuItems,
    required this.isLoadingMenu,
    required this.menuError,
    required this.onRetryMenu,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    return RefreshIndicator(
      onRefresh: () async => onRetryMenu(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AdminHeader(onChangePassword: () => _openChangePassword(context)),
            ..._buildBody(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context) {
    if (isLoadingMenu && menuItems.isEmpty) {
      return const [Padding(padding: EdgeInsets.all(AppSpacing.page), child: SkeletonBox(height: 160))];
    }
    if (menuError && menuItems.isEmpty) {
      return [ErrorRetry(message: LocaleKeys.home_menu_error.tr(), onRetry: onRetryMenu)];
    }
    final sections = buildAdminMenuSections(menuItems);
    if (sections.isEmpty) {
      return [EmptyState(icon: Icons.lock_outline, title: LocaleKeys.home_no_access_title.tr(), subtitle: LocaleKeys.home_no_access_subtitle.tr())];
    }
    return [
      for (final section in sections)
        AdminMenuSection(
          title: section.group?.localizedName ?? LocaleKeys.admin_home_section_loose.tr(),
          screens: section.screens,
          onOpen: (screen) => AppRouteFactory.navigateTo(context, screen),
        ),
    ];
  }

  void _openChangePassword(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChangePasswordPage()));
  }
}

class _AdminHeader extends StatelessWidget {
  static const double _nameSize = AdminHomeTab._nameSize;

  final VoidCallback onChangePassword;

  const _AdminHeader({required this.onChangePassword});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final user = UserSession.current;
    final name = user?.firstName?.trim().isNotEmpty == true ? user!.firstName! : (user?.fullName ?? '');
    return BrandHeader(
      variant: BrandHeaderVariant.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Spacer(),
              const ThemeToggleButton(),
              const SizedBox(width: AppSpacing.sm),
              _AccountMenu(onChangePassword: onChangePassword),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(adminRoleLabelKey(user).tr(), style: AppTextStyles.bodyLarge.copyWith(color: palette.onHero2, fontWeight: FontWeight.w500)),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.pageTitle.copyWith(color: palette.onHero, fontSize: _nameSize, height: 1.05),
          ),
        ],
      ),
    );
  }
}

/// El menú «⋮» de la cabecera con lo que es de la cuenta y no de una pantalla.
class _AccountMenu extends StatelessWidget {
  final VoidCallback onChangePassword;

  const _AccountMenu({required this.onChangePassword});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VoidCallback>(
      tooltip: LocaleKeys.admin_home_menu_label.tr(),
      onSelected: (action) => action(),
      itemBuilder: (menuContext) => [
        PopupMenuItem(value: () => showLanguageSheet(context), child: Text(LocaleKeys.admin_home_language.tr())),
        PopupMenuItem(value: onChangePassword, child: Text(LocaleKeys.admin_home_change_password.tr())),
        PopupMenuItem(value: () => confirmAndLogOut(context), child: Text(LocaleKeys.admin_home_log_out.tr())),
      ],
      child: IgnorePointer(
        child: HeroIconButton(icon: Icons.more_vert, semanticLabel: LocaleKeys.admin_home_menu_label.tr(), onTap: () {}),
      ),
    );
  }
}
