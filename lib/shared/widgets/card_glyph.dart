import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_colors.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';

/// Una tarjeta de árbitro dibujada: un rectángulo amarillo o rojo con las esquinas redondeadas. Siempre va con su cuenta al
/// lado, así que el color no es lo único que dice de cuál se trata.
class CardGlyph extends StatelessWidget {
  static const double _cornerRadius = 3;

  final Color color;

  const CardGlyph({super.key, required this.color});

  const CardGlyph.yellow({super.key}) : color = AppColors.cardYellow;

  const CardGlyph.red({super.key}) : color = AppColors.cardRed;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: AppSizes.cardGlyphWidth,
        height: AppSizes.cardGlyphHeight,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(_cornerRadius)),
      ),
    );
  }
}
