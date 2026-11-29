import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// El estado «algo salió mal»: qué falló y un botón para volver a intentarlo.
class ErrorRetry extends StatelessWidget {
  static const double _iconTileRadius = 22;
  static const double _iconSize = 28;
  static const double _maxTextWidth = 280;

  final String message;
  final VoidCallback onRetry;

  const ErrorRetry({super.key, required this.message, required this.onRetry});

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
                decoration: BoxDecoration(color: palette.liveSoft, borderRadius: BorderRadius.circular(_iconTileRadius)),
                child: Icon(Icons.cloud_off_outlined, color: palette.liveInk, size: _iconSize),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(message, textAlign: TextAlign.center, style: AppTextStyles.body.copyWith(color: palette.ink2)),
              const SizedBox(height: AppSpacing.xl),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(LocaleKeys.common_retry.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
