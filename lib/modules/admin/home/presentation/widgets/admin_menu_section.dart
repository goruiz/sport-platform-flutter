import 'package:flutter/material.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/section_header.dart';

/// Un grupo del menú del administrador (Competición, Equipos y categorías…) con sus pantallas en filas tocables.
class AdminMenuSection extends StatelessWidget {
  static const double _iconTile = 40;
  static const double _iconTileRadius = 14;

  final String title;
  final List<MenuItemModel> screens;
  final ValueChanged<MenuItemModel> onOpen;

  const AdminMenuSection({super.key, required this.title, required this.screens, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.section, AppSpacing.page, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: SectionHeader(title: title),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final screen in screens) ...[
            _ScreenRow(screen: screen, onTap: () => onOpen(screen)),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _ScreenRow extends StatelessWidget {
  final MenuItemModel screen;
  final VoidCallback onTap;

  const _ScreenRow({required this.screen, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final description = screen.localizedDescription;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: AdminMenuSection._iconTile,
            height: AdminMenuSection._iconTile,
            decoration: BoxDecoration(color: palette.sunken, borderRadius: BorderRadius.circular(AdminMenuSection._iconTileRadius)),
            child: Icon(MenuItemModel.iconFromString(screen.icon), color: palette.ink, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(screen.localizedName, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                if (description != null)
                  Text(description, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: palette.ink3),
        ],
      ),
    );
  }
}
