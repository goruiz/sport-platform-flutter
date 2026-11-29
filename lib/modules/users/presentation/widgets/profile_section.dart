import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Un bloque del perfil con su rótulo arriba (si lo lleva): las filas van juntas en una sola tarjeta, separadas por una
/// línea fina.
class ProfileSection extends StatelessWidget {
  final String? title;
  final List<Widget> children;

  const ProfileSection({super.key, this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final label = title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
            child: Semantics(header: true, child: Text(label.toUpperCase(), style: AppTextStyles.overline.copyWith(color: context.palette.ink3))),
          ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: AppSpacing.lg, endIndent: AppSpacing.lg, color: context.palette.line),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Un dato de solo lectura: su icono, su nombre y el valor al lado. Un dato que falta se muestra con la pastilla «Falta» (no
/// solo con un guion), porque a veces es lo único que impide jugar.
class ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;

  /// Un dato que hace falta para jugar: si está vacío se destaca con «Falta» en lugar de un guion.
  final bool isRequired;

  const ProfileInfoRow({super.key, required this.icon, required this.label, required this.value, this.isRequired = false});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final hasValue = value != null && value!.trim().isNotEmpty;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, color: palette.ink2),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTextStyles.body.copyWith(color: palette.ink)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Align(alignment: Alignment.centerRight, child: _buildValue(palette, hasValue))),
          ],
        ),
      ),
    );
  }

  Widget _buildValue(AppPalette palette, bool hasValue) {
    if (!hasValue && isRequired) return StatusPill(label: LocaleKeys.mobile_profile_missing.tr(), tone: StatusTone.warn);
    return Text(hasValue ? value! : '—', textAlign: TextAlign.end, style: AppTextStyles.body.copyWith(color: hasValue ? palette.ink2 : palette.ink3));
  }
}

/// Una fila tocable: icono, nombre, el valor actual (si lo hay) y una flecha (si lleva a otra pantalla). Una acción que
/// no se deshace (eliminar la cuenta) va con [color] rojo y sin flecha.
class ProfileActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;
  final Color? color;
  final bool showsChevron;

  const ProfileActionRow({super.key, required this.icon, required this.label, required this.onTap, this.value, this.color, this.showsChevron = true});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textColor = color ?? palette.ink;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              Icon(icon, color: color ?? palette.ink2),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(label, style: AppTextStyles.body.copyWith(color: textColor))),
              if (value != null) ...[Text(value!, style: AppTextStyles.secondary.copyWith(color: palette.ink3)), const SizedBox(width: AppSpacing.xs)],
              if (showsChevron) Icon(Icons.chevron_right, color: palette.ink3),
            ],
          ),
        ),
      ),
    );
  }
}

/// Una fila de aviso dentro de un bloque del perfil: un texto y, si algo falló, el botón para reintentar.
class ProfileMessageRow extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ProfileMessageRow({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(child: Text(message, style: AppTextStyles.bodyMuted.copyWith(color: context.palette.ink2))),
          if (onRetry != null) TextButton(onPressed: onRetry, child: Text(LocaleKeys.common_retry.tr())),
        ],
      ),
    );
  }
}
