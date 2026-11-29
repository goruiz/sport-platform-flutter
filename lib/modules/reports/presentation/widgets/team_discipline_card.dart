import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/reports/domain/team_report.dart';
import 'package:sport_platform/shared/enums/match_result.dart';
import 'package:sport_platform/shared/enums/summary_status.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/card_glyph.dart';
import 'package:sport_platform/shared/widgets/form_chip.dart';

/// La racha y la disciplina del equipo: sus últimos resultados y las tarjetas y faltas de sus jugadores. La racha se sabe
/// con los partidos; lo demás llega con otra lectura y mientras tanto (o si falla) se ve «—» y, si falló, cómo reintentar.
class TeamDisciplineCard extends StatelessWidget {
  static const double _counterSize = 22;
  static const String _unknownValue = '—';

  final List<MatchResult> recentForm;
  final SummaryStatus disciplineStatus;
  final TeamDiscipline discipline;
  final VoidCallback? onRetry;

  const TeamDisciplineCard({super.key, required this.recentForm, required this.disciplineStatus, required this.discipline, this.onRetry});

  String _value(int count) => disciplineStatus == SummaryStatus.ready ? '$count' : _unknownValue;

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag_outlined, color: palette.actionInk),
              const SizedBox(width: AppSpacing.sm),
              Text(LocaleKeys.reports_streak_and_discipline.tr(), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
            ],
          ),
          if (recentForm.isNotEmpty) ...[const SizedBox(height: AppSpacing.md), FormChipsRow(results: recentForm)],
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              _Counter(glyph: const CardGlyph.yellow(), value: _value(discipline.yellowCards), label: LocaleKeys.reports_yellow_cards.tr()),
              _Counter(glyph: const CardGlyph.red(), value: _value(discipline.redCards), label: LocaleKeys.reports_red_cards.tr()),
              _Counter(value: _value(discipline.fouls), label: LocaleKeys.reports_fouls.tr()),
            ],
          ),
          if (disciplineStatus == SummaryStatus.failed) ...[const SizedBox(height: AppSpacing.md), _buildRetryRow(palette)],
        ],
      ),
    );
  }

  Widget _buildRetryRow(AppPalette palette) {
    return Row(
      children: [
        Expanded(child: Text(LocaleKeys.reports_team_stats_error.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3))),
        if (onRetry != null) TextButton(onPressed: onRetry, child: Text(LocaleKeys.common_retry.tr())),
      ],
    );
  }
}

/// Una cuenta de disciplina: su número (con la tarjeta dibujada si es de tarjetas) y lo que cuenta debajo.
class _Counter extends StatelessWidget {
  final Widget? glyph;
  final String value;
  final String label;

  const _Counter({this.glyph, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (glyph != null) ...[glyph!, const SizedBox(width: AppSpacing.tight)],
              Text(value, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: TeamDisciplineCard._counterSize, fontWeight: FontWeight.w700)),
            ],
          ),
          Text(label, style: AppTextStyles.caption.copyWith(color: palette.ink3, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
