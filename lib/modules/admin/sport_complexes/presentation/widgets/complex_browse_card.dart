import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// Una opción de los dos primeros pasos del recorrido: un administrador o un complejo, con lo que hay dentro. Tocarla entra.
class ComplexBrowseCard extends StatelessWidget {
  static const double _iconTileSize = 44;
  static const double _iconSize = 22;

  final IconData icon;
  final String title;

  /// Lo que no tiene nombre propio («Canchas sin complejo», «Organización sin nombre») se lee atenuado.
  final bool isTitleFallback;
  final String? subtitle;
  final List<String> figures;
  final List<Widget> badges;
  final VoidCallback onTap;

  const ComplexBrowseCard({
    super.key,
    required this.icon,
    required this.title,
    this.isTitleFallback = false,
    this.subtitle,
    this.figures = const [],
    this.badges = const [],
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final subtitleText = subtitle;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: _iconTileSize,
            height: _iconTileSize,
            decoration: BoxDecoration(color: palette.actionSoft, borderRadius: BorderRadius.circular(AppRadius.compact)),
            child: Icon(icon, size: _iconSize, color: palette.actionInk),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle.copyWith(color: isTitleFallback ? palette.ink2 : palette.ink)),
                if (subtitleText != null && subtitleText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.hairline),
                    child: Text(subtitleText, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
                  ),
                if (figures.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(figures.join(' · '), style: AppTextStyles.caption.copyWith(color: palette.ink2)),
                  ),
                if (badges.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: badges),
                  ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: palette.ink3),
        ],
      ),
    );
  }
}
