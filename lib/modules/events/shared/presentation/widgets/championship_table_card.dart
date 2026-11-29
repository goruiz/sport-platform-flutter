import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/modules/events/shared/presentation/utils/championship_labels.dart';
import 'package:sport_platform/shared/widgets/standings_table.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// La tabla de puntos de una etapa (la liga, el suizo o un grupo), con su título.
class ChampionshipTableCard extends StatelessWidget {
  final ChampionshipTableModel table;

  /// Cuántas de sus primeras filas pasan a la eliminatoria; 0 si ninguna.
  final int advancingRows;

  /// El equipo de quien mira: su fila se resalta.
  final String? myTeamId;

  const ChampionshipTableCard({
    super.key,
    required this.table,
    required this.advancingRows,
    this.myTeamId,
  });

  @override
  Widget build(BuildContext context) {
    final title = describeTable(table);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm, left: AppSpacing.xs),
          child: Text(
            title.key.tr(args: title.args),
            style: TextStyle(
              color: context.palette.ink,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        StandingsTable(
          rows: table.entries.map(_toRow).toList(),
          advancingRows: advancingRows,
          showGoalDifference: true,
        ),
      ],
    );
  }

  StandingsTableRow _toRow(ChampionshipTableEntryModel entry) =>
      StandingsTableRow(
        position: entry.position,
        teamName: entry.teamName,
        played: entry.played,
        won: entry.won,
        drawn: entry.drawn,
        lost: entry.lost,
        goalDifference: entry.goalDifference,
        points: entry.points,
        isMine: entry.teamId == myTeamId,
      );
}
