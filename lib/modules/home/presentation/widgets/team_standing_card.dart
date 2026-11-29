import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/home/domain/home_summaries.dart';
import 'package:sport_platform/shared/enums/match_result.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/form_chip.dart';

/// «Tu equipo en la liga»: en qué puesto va, con cuántos puntos, cuántos partidos jugó, cuánto le falta para el equipo de
/// arriba, cómo le fue en los últimos partidos y el enlace a la tabla completa.
class TeamStandingCard extends StatelessWidget {
  static const double _rankMinWidth = 70;
  static const double _rankNumberSize = 38;

  final String teamName;
  final TeamStandingSummary standing;
  final List<MatchResult> recentForm;
  final VoidCallback onOpenTable;

  const TeamStandingCard({
    super.key,
    required this.teamName,
    required this.standing,
    required this.recentForm,
    required this.onOpenTable,
  });

  String _detailLine() {
    final namedArgs = {'played': '${standing.played}'};
    if (standing.isLeader) return LocaleKeys.home_standing_leader_line.tr(namedArgs: namedArgs);
    return LocaleKeys.home_standing_gap_line.tr(
      namedArgs: {...namedArgs, 'gap': '${standing.pointsToPrevious}', 'position': '${standing.previousPosition}'},
    );
  }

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
              Semantics(
                label: LocaleKeys.home_standing_rank_of.tr(namedArgs: {'position': '${standing.position}', 'total': '${standing.total}'}),
                child: ExcludeSemantics(
                  child: Container(
                    constraints: const BoxConstraints(minWidth: _rankMinWidth),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.snug, horizontal: AppSpacing.sm),
                    decoration: BoxDecoration(color: palette.actionSoft, borderRadius: BorderRadius.circular(AppRadius.row)),
                    child: Column(
                      children: [
                        Text('${standing.position}', style: AppTextStyles.score.copyWith(color: palette.actionInk, fontSize: _rankNumberSize)),
                        Text(
                          LocaleKeys.home_standing_of_total.tr(namedArgs: {'total': '${standing.total}'}),
                          style: AppTextStyles.footnote.copyWith(color: palette.actionInk, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.control),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.home_standing_points_line.tr(namedArgs: {'team': teamName, 'points': '${standing.points}'}),
                      style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: 16),
                    ),
                    Text(_detailLine(), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.control),
          Divider(color: palette.line),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FormChipsRow(results: recentForm),
              TextButton(
                onPressed: onOpenTable,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(LocaleKeys.home_standing_view_table.tr()),
                    const Icon(Icons.chevron_right, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
