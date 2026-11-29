import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/reports/domain/team_report.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// El balance del equipo: una barra con la parte de partidos ganados, empatados y perdidos y debajo cuántos son de cada
/// tipo. Cada tipo se lee por su nombre y su número, no solo por el color de su tramo.
class TeamBalanceCard extends StatelessWidget {
  static const double _barHeight = 14;
  static const double _barGap = 4;
  static const double _kpiSize = 30;

  final TeamRecord record;

  const TeamBalanceCard({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: palette.actionInk),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  LocaleKeys.reports_balance_title.tr(namedArgs: {'count': '${record.played}'}),
                  style: AppTextStyles.cardTitle.copyWith(color: palette.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildBar(palette),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              _Kpi(value: record.won, label: LocaleKeys.reports_won.tr()),
              _Kpi(value: record.drawn, label: LocaleKeys.reports_drawn.tr()),
              _Kpi(value: record.lost, label: LocaleKeys.reports_lost.tr()),
            ],
          ),
        ],
      ),
    );
  }

  /// Un tramo por tipo de resultado, ancho según cuántos partidos son; el que no tiene ninguno no se dibuja.
  Widget _buildBar(AppPalette palette) {
    final segments = [
      (count: record.won, color: palette.fillOf(StatusTone.ok)),
      (count: record.drawn, color: palette.fillOf(StatusTone.mute)),
      (count: record.lost, color: palette.fillOf(StatusTone.live)),
    ].where((segment) => segment.count > 0).toList();
    return ExcludeSemantics(
      child: SizedBox(
        height: _barHeight,
        child: Row(
          // Sin estirar, cada tramo mediría cero de alto: no tiene hijo que le dé una altura.
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < segments.length; index++) ...[
              if (index > 0) const SizedBox(width: _barGap),
              Expanded(
                flex: segments[index].count,
                child: DecoratedBox(decoration: BoxDecoration(color: segments[index].color, borderRadius: BorderRadius.circular(_barHeight / 2))),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  final int value;
  final String label;

  const _Kpi({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Expanded(
      child: Column(
        children: [
          Text('$value', style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: TeamBalanceCard._kpiSize, fontWeight: FontWeight.w700)),
          Text(label, style: AppTextStyles.caption.copyWith(color: palette.ink3, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
