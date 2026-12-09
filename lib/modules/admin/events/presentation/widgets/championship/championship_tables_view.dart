import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_rules.dart';
import 'package:sport_platform/modules/admin/events/presentation/utils/admin_text_translation.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/championship_phase.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Las tablas de puntos del campeonato: la de la liga, una por grupo en la fase de grupos o la clasificación suiza. Las filas
/// que pasan a la eliminatoria llevan una barra verde y la cabecera dice cuántas son.
class ChampionshipTablesView extends StatelessWidget {
  final ChampionshipModel championship;

  const ChampionshipTablesView({super.key, required this.championship});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    if (championship.tables.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Text(LocaleKeys.admin_championship_tables_none.tr(), textAlign: TextAlign.center, style: AppTextStyles.body.copyWith(color: palette.ink2)),
      );
    }
    final showsOpponentsPoints = championship.tables.any((table) => table.phase == ChampionshipPhase.swiss);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final table in championship.tables) ...[
          _TableSection(table: table, advancingCount: championship.teamsAdvancingPerTable),
          const SizedBox(height: AppSpacing.xl),
        ],
        _Legend(showsOpponentsPoints: showsOpponentsPoints),
      ],
    );
  }
}

class _TableSection extends StatelessWidget {
  final ChampionshipTableModel table;
  final int? advancingCount;

  const _TableSection({required this.table, required this.advancingCount});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final advancing = advancingCount ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(describeTable(table).translate(), style: AppTextStyles.sectionTitle.copyWith(color: palette.ink)),
            if (advancing > 0)
              StatusPill(label: LocaleKeys.admin_championship_tables_advancing_count.tr(namedArgs: {'count': '$advancing'}), tone: StatusTone.ok),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (table.entries.isEmpty)
          Text(LocaleKeys.admin_championship_tables_empty.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink3))
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.compact),
            child: Column(
              children: [
                for (final entry in table.entries)
                  _StandingTile(
                    entry: entry,
                    isAdvancing: isAdvancingPosition(entry.position, advancingCount),
                    showsOpponentsPoints: table.phase == ChampionshipPhase.swiss,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Un equipo de la tabla: su puesto, su nombre y sus puntos arriba; el resto de cifras, abajo en una línea.
class _StandingTile extends StatelessWidget {
  static const double _advancingBarWidth = 3;
  static const double _positionWidth = 28;

  final ChampionshipTableEntryModel entry;
  final bool isAdvancing;
  final bool showsOpponentsPoints;

  const _StandingTile({required this.entry, required this.isAdvancing, required this.showsOpponentsPoints});

  String get _statsLine {
    final stats = [
      '${LocaleKeys.admin_championship_tables_played.tr()} ${entry.played}',
      '${LocaleKeys.admin_championship_tables_won.tr()} ${entry.won}',
      '${LocaleKeys.admin_championship_tables_drawn.tr()} ${entry.drawn}',
      '${LocaleKeys.admin_championship_tables_lost.tr()} ${entry.lost}',
      '${LocaleKeys.admin_championship_tables_goals_for.tr()} ${entry.goalsFor}',
      '${LocaleKeys.admin_championship_tables_goals_against.tr()} ${entry.goalsAgainst}',
      '${LocaleKeys.admin_championship_tables_goal_difference.tr()} ${entry.goalDifference > 0 ? '+' : ''}${entry.goalDifference}',
      if (showsOpponentsPoints) '${LocaleKeys.admin_championship_tables_opponents_points.tr()} ${entry.opponentsPoints}',
    ];
    return stats.join('  ·  ');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.snug, horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          left: BorderSide(color: isAdvancing ? palette.action : Colors.transparent, width: _advancingBarWidth),
          bottom: BorderSide(color: palette.line),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: _positionWidth,
                child: Text('${entry.position}', style: AppTextStyles.cardTitle.copyWith(color: palette.ink2)),
              ),
              Expanded(
                child: Text(entry.teamName, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${entry.points} ${LocaleKeys.admin_championship_tables_points.tr()}',
                style: AppTextStyles.cardTitle.copyWith(color: palette.actionInk, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: _positionWidth, top: AppSpacing.xs),
            child: Text(_statsLine, style: AppTextStyles.footnote.copyWith(color: palette.ink3)),
          ),
        ],
      ),
    );
  }
}

/// Lo que significa cada abreviatura de las filas: «PJ Partidos jugados · G Ganados…».
class _Legend extends StatelessWidget {
  final bool showsOpponentsPoints;

  const _Legend({required this.showsOpponentsPoints});

  @override
  Widget build(BuildContext context) {
    final entries = [
      (LocaleKeys.admin_championship_tables_played, LocaleKeys.admin_championship_tables_played_title),
      (LocaleKeys.admin_championship_tables_won, LocaleKeys.admin_championship_tables_won_title),
      (LocaleKeys.admin_championship_tables_drawn, LocaleKeys.admin_championship_tables_drawn_title),
      (LocaleKeys.admin_championship_tables_lost, LocaleKeys.admin_championship_tables_lost_title),
      (LocaleKeys.admin_championship_tables_goals_for, LocaleKeys.admin_championship_tables_goals_for_title),
      (LocaleKeys.admin_championship_tables_goals_against, LocaleKeys.admin_championship_tables_goals_against_title),
      (LocaleKeys.admin_championship_tables_goal_difference, LocaleKeys.admin_championship_tables_goal_difference_title),
      if (showsOpponentsPoints) (LocaleKeys.admin_championship_tables_opponents_points, LocaleKeys.admin_championship_tables_opponents_points_title),
    ];
    final text = entries.map((entry) => '${entry.$1.tr()} ${entry.$2.tr()}').join('  ·  ');
    return Text(text, style: AppTextStyles.footnote.copyWith(color: context.palette.ink3));
  }
}
