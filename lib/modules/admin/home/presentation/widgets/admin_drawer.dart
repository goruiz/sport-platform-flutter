import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/models/user_entity.dart';
import 'package:de_rebote/core/modules/menu_item_model.dart';
import 'package:de_rebote/core/modules/module_urls.dart';
import 'package:de_rebote/core/services/user_session.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/modules/admin/home/domain/admin_menu_sections.dart';
import 'package:de_rebote/modules/admin/home/domain/admin_role_label.dart';
import 'package:de_rebote/shared/widgets/brand_header.dart';
import 'package:de_rebote/shared/widgets/error_retry.dart';
import 'package:de_rebote/shared/widgets/initials_avatar.dart';
import 'package:de_rebote/shared/widgets/skeleton_box.dart';

/// El menú lateral del administrador: quién es, las pantallas que el backend le da agrupadas como en el panel web y, fijo
/// abajo, lo que es de su cuenta (idioma, contraseña y cerrar sesión). Solo dibuja y avisa: quien lo usa cierra el menú y
/// abre la pantalla, porque una acción con diálogo necesita un contexto que siga vivo cuando el menú ya se cerró.
class AdminDrawer extends StatelessWidget {
  static const double _avatarSize = 52;
  static const double _iconTile = 36;
  static const double _skeletonRowHeight = 44;
  static const int _skeletonRows = 5;

  final List<MenuItemModel> menuItems;
  final bool isLoadingMenu;
  final bool menuError;
  final VoidCallback onRetryMenu;
  final ValueChanged<MenuItemModel> onOpenScreen;
  final VoidCallback onChangeLanguage;
  final VoidCallback onChangePassword;
  final VoidCallback onOpenPrivacy;
  final VoidCallback onLogOut;

  const AdminDrawer({
    super.key,
    required this.menuItems,
    required this.isLoadingMenu,
    required this.menuError,
    required this.onRetryMenu,
    required this.onOpenScreen,
    required this.onChangeLanguage,
    required this.onChangePassword,
    required this.onOpenPrivacy,
    required this.onLogOut,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Drawer(
      backgroundColor: palette.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DrawerHeader(user: UserSession.current),
          Expanded(child: _buildMenu()),
          _AccountFooter(onChangeLanguage: onChangeLanguage, onChangePassword: onChangePassword, onOpenPrivacy: onOpenPrivacy, onLogOut: onLogOut),
        ],
      ),
    );
  }

  Widget _buildMenu() {
    if (isLoadingMenu && menuItems.isEmpty) return const _MenuSkeleton();
    if (menuError && menuItems.isEmpty) {
      return ErrorRetry(message: LocaleKeys.home_menu_error.tr(), onRetry: onRetryMenu);
    }
    final sections = buildAdminMenuSections(menuItems);
    if (sections.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Text(LocaleKeys.home_no_access_title.tr(), textAlign: TextAlign.center, style: AppTextStyles.body),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.md),
      children: [
        for (final section in sections)
          if (section.group == null)
            for (final screen in section.screens) _ScreenTile(screen: screen, onTap: () => onOpenScreen(screen))
          else
            _GroupTile(group: section.group!, screens: section.screens, onOpenScreen: onOpenScreen),
      ],
    );
  }
}

/// El dashboard es la pantalla en la que ya se está: su entrada se ve elegida y tocarla solo cierra el menú.
bool _isCurrentScreen(MenuItemModel screen) => screen.url?.trim().toLowerCase() == ModuleUrls.dashboard;

class _DrawerHeader extends StatelessWidget {
  final UserEntity? user;

  const _DrawerHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final email = user?.email;
    return BrandHeader(
      variant: BrandHeaderVariant.compact,
      child: Row(
        children: [
          InitialsAvatar(name: user?.fullName ?? '', size: AdminDrawer._avatarSize),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sectionTitle.copyWith(color: palette.onHero),
                ),
                const SizedBox(height: AppSpacing.hairline),
                Text(adminRoleLabelKey(user).tr(), style: AppTextStyles.caption.copyWith(color: palette.onHero2)),
                if (email != null && email.isNotEmpty)
                  Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.onHero2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Un grupo del menú (Competición, Equipos y categorías…) que se despliega para enseñar sus pantallas.
class _GroupTile extends StatelessWidget {
  final MenuItemModel group;
  final List<MenuItemModel> screens;
  final ValueChanged<MenuItemModel> onOpenScreen;

  const _GroupTile({required this.group, required this.screens, required this.onOpenScreen});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      // El tema por defecto de ExpansionTile dibuja una línea arriba y abajo: aquí el separador es el propio espacio.
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          childrenPadding: const EdgeInsets.only(left: AppSpacing.lg),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.compact)),
          collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.compact)),
          iconColor: palette.actionInk,
          collapsedIconColor: palette.ink3,
          leading: _IconTile(icon: MenuItemModel.iconFromString(group.icon), color: palette.ink2, background: palette.sunken),
          title: Text(group.localizedName, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
          children: [for (final screen in screens) _ScreenTile(screen: screen, onTap: () => onOpenScreen(screen))],
        ),
      ),
    );
  }
}

class _ScreenTile extends StatelessWidget {
  final MenuItemModel screen;
  final VoidCallback onTap;

  const _ScreenTile({required this.screen, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isCurrent = _isCurrentScreen(screen);
    final textColor = isCurrent ? palette.actionInk : palette.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Semantics(
        button: true,
        selected: isCurrent,
        child: Material(
          color: isCurrent ? palette.actionSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.compact),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.compact),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    _IconTile(
                      icon: isCurrent ? MenuItemModel.iconFromString(screen.icon) : MenuItemModel.iconOutlinedFromString(screen.icon),
                      color: isCurrent ? palette.onAction : palette.ink2,
                      background: isCurrent ? palette.action : palette.sunken,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        screen.localizedName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(color: textColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El cuadro redondeado con el icono de una opción o de un grupo.
class _IconTile extends StatelessWidget {
  static const double _iconSize = 20;

  final IconData icon;
  final Color color;
  final Color background;

  const _IconTile({required this.icon, required this.color, required this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AdminDrawer._iconTile,
      height: AdminDrawer._iconTile,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.compact)),
      child: Icon(icon, color: color, size: _iconSize),
    );
  }
}

class _MenuSkeleton extends StatelessWidget {
  const _MenuSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          for (var row = 0; row < AdminDrawer._skeletonRows; row++) ...[
            const SkeletonBox(height: AdminDrawer._skeletonRowHeight),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

/// Lo que es de la cuenta y no de una pantalla, siempre a la vista al pie del menú.
class _AccountFooter extends StatelessWidget {
  final VoidCallback onChangeLanguage;
  final VoidCallback onChangePassword;
  final VoidCallback onOpenPrivacy;
  final VoidCallback onLogOut;

  const _AccountFooter({
    required this.onChangeLanguage,
    required this.onChangePassword,
    required this.onOpenPrivacy,
    required this.onLogOut,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: palette.line))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              _AccountTile(icon: Icons.language, label: LocaleKeys.admin_home_language.tr(), onTap: onChangeLanguage),
              _AccountTile(icon: Icons.lock_outline, label: LocaleKeys.admin_home_change_password.tr(), onTap: onChangePassword),
              _AccountTile(icon: Icons.privacy_tip_outlined, label: LocaleKeys.privacy_title.tr(), onTap: onOpenPrivacy),
              _AccountTile(icon: Icons.logout, label: LocaleKeys.admin_home_log_out.tr(), onTap: onLogOut, isDestructive: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _AccountTile({required this.icon, required this.label, required this.onTap, this.isDestructive = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = isDestructive ? palette.liveInk : palette.ink2;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.compact),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(label, style: AppTextStyles.body.copyWith(color: color, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      ),
    );
  }
}
