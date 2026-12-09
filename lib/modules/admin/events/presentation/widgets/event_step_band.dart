import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_button_styles.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// La franja del «siguiente paso» de un evento: dice por qué es lo siguiente y, si hay algo que hacer, trae su botón. Sin
/// botón es solo un aviso (un evento finalizado o cancelado ya no tiene nada que hacer).
class EventStepBand extends StatelessWidget {
  final String message;
  final StatusTone tone;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  const EventStepBand({super.key, required this.message, required this.tone, this.actionLabel, this.actionIcon, this.onAction});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = actionLabel;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: palette.softOf(tone), borderRadius: BorderRadius.circular(AppRadius.compact)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: AppTextStyles.secondary.copyWith(color: palette.inkOf(tone))),
          if (label != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                style: AppButtonStyles.soft(palette),
                onPressed: onAction,
                icon: Icon(actionIcon ?? Icons.arrow_forward, size: 18),
                label: Text(label),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
