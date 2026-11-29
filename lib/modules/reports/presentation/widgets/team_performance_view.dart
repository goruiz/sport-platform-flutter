import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/reports/domain/team_report.dart';
import 'package:sport_platform/modules/reports/presentation/providers/reports_notifier.dart';
import 'package:sport_platform/modules/reports/presentation/widgets/team_balance_card.dart';
import 'package:sport_platform/modules/reports/presentation/widgets/team_discipline_card.dart';
import 'package:sport_platform/modules/reports/presentation/widgets/team_goals_row.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/section_header.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

/// Cómo le va al equipo activo, con los partidos que ya tienen resultado: su balance, sus goles, su racha y disciplina y
/// cómo le fue en cada evento. Es lo que antes era la pantalla Reportes y ahora vive en «Rendimiento» de Equipo. No se
/// desplaza solo: va dentro de la lista de la pantalla.
class TeamPerformanceView extends StatelessWidget {
  static const double _skeletonHeight = 120;
  static const double _emptyStateHeight = 280;

  final ReportsNotifier notifier;

  const TeamPerformanceView({super.key, required this.notifier});

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ListenableBuilder(listenable: notifier, builder: (context, _) => _buildBody(context));
  }

  Widget _buildBody(BuildContext context) {
    if (notifier.loading) return const SkeletonBox(height: _skeletonHeight, radius: AppRadius.lg);
    final error = notifier.error;
    if (error != null) return ErrorRetry(message: error.tr(), onRetry: notifier.load);
    if (notifier.record.isEmpty) {
      return SizedBox(
        height: _emptyStateHeight,
        child: EmptyState(
          icon: Icons.trending_up,
          title: LocaleKeys.reports_no_results_title.tr(),
          subtitle: LocaleKeys.reports_no_results_subtitle.tr(),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TeamBalanceCard(record: notifier.record),
        const SizedBox(height: AppSpacing.md),
        TeamGoalsRow(record: notifier.record),
        const SizedBox(height: AppSpacing.md),
        TeamDisciplineCard(
          recentForm: notifier.recentForm,
          disciplineStatus: notifier.disciplineStatus,
          discipline: notifier.discipline,
          onRetry: notifier.load,
        ),
        if (notifier.byEvent.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(title: LocaleKeys.reports_by_event.tr()),
          const SizedBox(height: AppSpacing.sm),
          for (final entry in notifier.byEvent) _EventRecordRow(eventName: entry.eventName, record: entry.record),
        ],
      ],
    );
  }
}

/// Cómo le fue al equipo en un evento: su nombre y «5G 1E 2P».
class _EventRecordRow extends StatelessWidget {
  final String eventName;
  final TeamRecord record;

  const _EventRecordRow({required this.eventName, required this.record});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(child: Text(eventName, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.cardTitle.copyWith(color: palette.ink))),
          const SizedBox(width: AppSpacing.md),
          Text(
            LocaleKeys.reports_event_summary.tr(namedArgs: {'won': '${record.won}', 'drawn': '${record.drawn}', 'lost': '${record.lost}'}),
            style: AppTextStyles.secondary.copyWith(color: palette.ink2, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
