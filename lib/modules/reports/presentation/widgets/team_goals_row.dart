import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/reports/domain/team_report.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// Los goles del equipo en tres fichas iguales: a favor, en contra y la diferencia (con su signo).
class TeamGoalsRow extends StatelessWidget {
  static const double _valueSize = 24;

  final TeamRecord record;

  const TeamGoalsRow({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final difference = record.goalDifference;
    // Las tres fichas miden lo mismo aunque el nombre de una se parta en dos líneas.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GoalTile(value: '${record.goalsFor}', label: LocaleKeys.reports_goals_for.tr()),
          const SizedBox(width: AppSpacing.sm),
          _GoalTile(value: '${record.goalsAgainst}', label: LocaleKeys.reports_goals_against.tr()),
          const SizedBox(width: AppSpacing.sm),
          _GoalTile(value: difference > 0 ? '+$difference' : '$difference', label: LocaleKeys.reports_goal_difference.tr()),
        ],
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  final String value;
  final String label;

  const _GoalTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.md),
        child: Column(
          children: [
            Text(
              value,
              style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: TeamGoalsRow._valueSize, fontWeight: FontWeight.w700),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(color: palette.ink3, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
