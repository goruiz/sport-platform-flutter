import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/courts/domain/court_day_bar.dart';

/// El día de una cancha de un vistazo: una barra con todo el horario de atención en verde (libre) y, encima, un tramo
/// naranja por cada partido, con las horas rotuladas debajo. Solo dibuja: lo que ocupa cada partido se escribe aparte.
class CourtDayBar extends StatelessWidget {
  static const double _barHeight = 14;

  final List<DayBarSegment> segments;
  final List<int> scaleHours;

  /// Lo que lee un lector de pantalla en lugar de las barras («Ocupación de Cancha 1»).
  final String semanticLabel;

  const CourtDayBar({super.key, required this.segments, required this.scaleHours, required this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildBar(palette),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final hour in scaleHours)
                  Text(hour.toString().padLeft(2, '0'), style: AppTextStyles.footnote.copyWith(color: palette.ink3)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(AppPalette palette) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return ClipRRect(
          borderRadius: BorderRadius.circular(_barHeight / 2),
          child: SizedBox(
            height: _barHeight,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: palette.fillOf(StatusTone.ok).withValues(alpha: 0.35))),
                for (final segment in segments)
                  Positioned(
                    left: segment.start * width,
                    width: segment.width * width,
                    top: 0,
                    bottom: 0,
                    child: ColoredBox(color: palette.fillOf(StatusTone.warn)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
