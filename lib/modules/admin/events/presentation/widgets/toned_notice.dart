import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Un aviso dentro de la pantalla: un icono y una frase sobre el fondo suave de su tono. El color nunca va solo, siempre con
/// el icono y la frase.
class TonedNotice extends StatelessWidget {
  final StatusTone tone;
  final String message;
  final IconData? icon;

  const TonedNotice({super.key, required this.tone, required this.message, this.icon});

  static IconData _defaultIcon(StatusTone tone) => switch (tone) {
        StatusTone.ok => Icons.check_circle_outline,
        StatusTone.warn => Icons.warning_amber_outlined,
        StatusTone.live => Icons.error_outline,
        StatusTone.info || StatusTone.mute => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: palette.softOf(tone), borderRadius: BorderRadius.circular(AppRadius.compact)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? _defaultIcon(tone), color: palette.inkOf(tone)),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(message, style: AppTextStyles.secondary.copyWith(color: palette.inkOf(tone)))),
        ],
      ),
    );
  }
}
