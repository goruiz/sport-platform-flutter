import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

enum SnackbarType {
  success(StatusTone.ok, Icons.check_circle_outline),
  error(StatusTone.live, Icons.error_outline),
  warning(StatusTone.warn, Icons.warning_amber_outlined),
  info(StatusTone.info, Icons.info_outline);

  final StatusTone tone;
  final IconData icon;

  const SnackbarType(this.tone, this.icon);
}

/// Los avisos breves de la app: una pastilla del color del texto (`ink`) con el mensaje en el color del fondo, igual en
/// claro y en oscuro. El tipo se lee por su icono y por el mensaje, nunca solo por un color.
class AppSnackbar {
  static void success(BuildContext context, String message) => _show(context, message: message, type: SnackbarType.success);

  static void error(BuildContext context, String message) => _show(context, message: message, type: SnackbarType.error);

  static void warning(BuildContext context, String message) => _show(context, message: message, type: SnackbarType.warning);

  static void info(BuildContext context, String message) => _show(context, message: message, type: SnackbarType.info);

  static void _show(
    BuildContext context, {
    required String message,
    required SnackbarType type,
  }) {
    final palette = context.palette;
    // La pastilla es del color opuesto al modo: el icono usa los tonos del modo contrario para destacar sobre ella.
    final inversePalette = Theme.of(context).brightness == Brightness.dark ? AppPalette.light : AppPalette.dark;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(AppSpacing.lg),
          padding: EdgeInsets.zero,
          backgroundColor: Colors.transparent,
          elevation: 0,
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: palette.ink,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: palette.shadowLarge,
            ),
            child: Row(
              children: [
                Icon(type.icon, color: inversePalette.inkOf(type.tone), size: 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyles.secondary.copyWith(color: palette.bg, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }
}
