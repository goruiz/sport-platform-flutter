import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// El título de una sección de una pantalla, con un enlace de texto ([trailing]) o cualquier otro control ([action]) a la
/// derecha. El espacio de arriba y de los lados lo pone quien la usa.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;
  final Widget? action;

  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailingTap,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink)),
          ),
        ),
        if (trailing != null)
          TextButton(
            onPressed: onTrailingTap,
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(trailing!, style: AppTextStyles.secondary.copyWith(color: palette.actionInk, fontWeight: FontWeight.w600)),
                Icon(Icons.chevron_right, size: 16, color: palette.actionInk),
              ],
            ),
          ),
        ?action,
      ],
    );
  }
}
