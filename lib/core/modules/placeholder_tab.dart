import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

class PlaceholderTab extends StatelessWidget {
  final MenuItemModel item;

  const PlaceholderTab({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final icon = MenuItemModel.iconFromString(item.icon);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: context.palette.action.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.palette.action.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(icon, color: context.palette.actionInk, size: 40),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              item.localizedName,
              style: TextStyle(
                color: context.palette.ink,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Próximamente',
              style: AppTextStyles.bodyMuted.copyWith(color: context.palette.ink2),
            ),
          ],
        ),
      ),
    );
  }
}
