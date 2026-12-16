import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Un aviso dentro de una pantalla: el texto sobre el fondo suave de su tono (una prueba gratis, un plan en gracia, un plan
/// fijado a mano). El tono se acompaña siempre de las palabras del aviso.
class BillingNotice extends StatelessWidget {
  final String message;
  final StatusTone tone;

  const BillingNotice({super.key, required this.message, required this.tone});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: palette.softOf(tone), borderRadius: BorderRadius.circular(AppRadius.compact)),
      child: Text(message, style: AppTextStyles.secondary.copyWith(color: palette.inkOf(tone))),
    );
  }
}
