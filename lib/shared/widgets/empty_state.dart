import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_button_styles.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// El estado «aquí no hay nada todavía»: un icono, qué pasa, qué hacer y, si hay una acción posible, un botón.
/// Siempre debe decirle a la persona por qué está vacío y qué puede hacer: nunca una pantalla en blanco.
class EmptyState extends StatelessWidget {
  static const double _iconTileRadius = 22;
  static const double _iconSize = 26;
  static const double _maxTextWidth = 280;

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onAdd;

  /// El texto y el icono del botón de [onAdd]; sin ellos es «Crear» con un «+».
  final String? actionLabel;
  final IconData actionIcon;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onAdd,
    this.actionLabel,
    this.actionIcon = Icons.add,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Si el sitio es corto (una pantalla baja, el texto grande) se desplaza en vez de desbordarse.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxTextWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.stateIconTile,
                height: AppSizes.stateIconTile,
                decoration: BoxDecoration(color: palette.sunken, borderRadius: BorderRadius.circular(_iconTileRadius)),
                child: Icon(icon, color: palette.ink3, size: _iconSize),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: 18),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(subtitle, textAlign: TextAlign.center, style: AppTextStyles.body.copyWith(color: palette.ink2)),
              ],
              if (onAdd != null) ...[
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  style: AppButtonStyles.soft(palette),
                  onPressed: onAdd,
                  icon: Icon(actionIcon),
                  label: Text(actionLabel ?? LocaleKeys.common_create.tr()),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
