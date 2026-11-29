import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';

/// Una fila de la tabla de posiciones, ya lista para dibujar.
class StandingsTableRow {
  final int position;
  final String teamName;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalDifference;
  final int points;

  /// Es el equipo de quien mira: su fila se resalta y dice «Tu equipo».
  final bool isMine;

  const StandingsTableRow({
    required this.position,
    required this.teamName,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    this.goalDifference = 0,
    required this.points,
    this.isMine = false,
  });
}

/// Las medidas de las columnas, compartidas por el encabezado y las filas para que queden alineadas.
abstract final class _Columns {
  static const double position = 24;
  static const double count = 26;
  static const double goalDifference = 30;
  static const double points = 34;

  /// Por debajo de este ancho de fila el escudo no cabe sin quitarle el sitio al nombre del equipo.
  static const double crestMinRowWidth = 320;
}

/// La tabla de posiciones: posición, equipo, PJ, G, E, P, DG (si se pide) y Pts. Las primeras [advancingRows] filas son la
/// zona que pasa a la siguiente fase: llevan una barra verde a la izquierda y la leyenda la explica (el color no va solo).
/// Su fila de [StandingsTableRow.isMine] se resalta. El encabezado ([StandingsTableHeader]) se puede fijar aparte si la
/// tabla se desplaza.
class StandingsTable extends StatelessWidget {
  final List<StandingsTableRow> rows;
  final int advancingRows;
  final bool showGoalDifference;

  const StandingsTable({super.key, required this.rows, this.advancingRows = 0, this.showGoalDifference = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.compact),
          child: Column(
            children: [
              StandingsTableHeader(showGoalDifference: showGoalDifference),
              for (final row in rows)
                StandingsTableRowTile(row: row, isInZone: row.position <= advancingRows, showGoalDifference: showGoalDifference),
            ],
          ),
        ),
        if (advancingRows > 0) StandingsZoneLegend(advancingRows: advancingRows),
      ],
    );
  }
}

/// La fila de títulos de las columnas.
class StandingsTableHeader extends StatelessWidget {
  final bool showGoalDifference;

  const StandingsTableHeader({super.key, required this.showGoalDifference});

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Container(
      color: context.palette.surface2,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.snug, horizontal: AppSpacing.md),
      child: Row(
        children: [
          const _HeaderCell('#', width: _Columns.position),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: _HeaderText(LocaleKeys.leagues_standings_col_team.tr(), align: TextAlign.start)),
          _HeaderCell(LocaleKeys.leagues_standings_col_played.tr(), width: _Columns.count),
          _HeaderCell(LocaleKeys.leagues_standings_col_won.tr(), width: _Columns.count),
          _HeaderCell(LocaleKeys.leagues_standings_col_drawn.tr(), width: _Columns.count),
          _HeaderCell(LocaleKeys.leagues_standings_col_lost.tr(), width: _Columns.count),
          if (showGoalDifference) _HeaderCell(LocaleKeys.leagues_standings_col_gd.tr(), width: _Columns.goalDifference),
          _HeaderCell(LocaleKeys.leagues_standings_col_pts.tr(), width: _Columns.points, isHighlighted: true),
        ],
      ),
    );
  }
}

/// Una fila de equipo. Sin medallas: los puestos 1-2-3 dorado, plata y bronce se confunden con la zona de clasificación.
class StandingsTableRowTile extends StatelessWidget {
  static const double _zoneBarWidth = 3;

  final StandingsTableRow row;
  final bool isInZone;
  final bool showGoalDifference;

  const StandingsTableRowTile({super.key, required this.row, required this.isInZone, required this.showGoalDifference});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Semantics(
      label: row.isMine ? '${row.position}. ${row.teamName}. ${LocaleKeys.mobile_teams_your_team.tr()}' : null,
      child: Container(
        decoration: BoxDecoration(
          color: row.isMine ? palette.actionSoft : palette.surface,
          border: Border(
            left: BorderSide(color: isInZone ? palette.action : Colors.transparent, width: _zoneBarWidth),
            bottom: BorderSide(color: palette.line),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.snug, horizontal: AppSpacing.md),
        child: Row(
          children: [
            _positionCell(palette),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _teamCell(palette)),
            _DataCell('${row.played}', width: _Columns.count, color: palette.ink2),
            _DataCell('${row.won}', width: _Columns.count, color: palette.ink2),
            _DataCell('${row.drawn}', width: _Columns.count, color: palette.ink2),
            _DataCell('${row.lost}', width: _Columns.count, color: palette.ink2),
            if (showGoalDifference) _DataCell(_signed(row.goalDifference), width: _Columns.goalDifference, color: palette.ink2),
            _DataCell('${row.points}', width: _Columns.points, color: palette.actionInk, isPoints: true),
          ],
        ),
      ),
    );
  }

  Widget _positionCell(AppPalette palette) {
    return SizedBox(
      width: _Columns.position,
      child: Text('${row.position}', textAlign: TextAlign.center, style: AppTextStyles.secondary.copyWith(color: palette.ink2, fontWeight: FontWeight.w600)),
    );
  }

  /// El escudo (si hay ancho para él), el nombre en hasta dos líneas y, si es el equipo de quien mira, «Tu equipo» debajo.
  Widget _teamCell(AppPalette palette) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rowWidth = constraints.maxWidth + _Columns.position + AppSpacing.sm + _dataColumnsWidth;
        final showCrest = rowWidth >= _Columns.crestMinRowWidth;
        return Row(
          children: [
            if (showCrest) ...[TeamCrest(name: row.teamName, size: AppSizes.crestRow), const SizedBox(width: AppSpacing.sm)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.teamName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.secondary.copyWith(color: palette.ink, fontWeight: row.isMine ? FontWeight.w700 : FontWeight.w500),
                  ),
                  if (row.isMine)
                    Text(LocaleKeys.mobile_teams_your_team.tr(), style: AppTextStyles.micro.copyWith(color: palette.actionInk, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  double get _dataColumnsWidth => _Columns.count * 4 + _Columns.points + (showGoalDifference ? _Columns.goalDifference : 0);

  static String _signed(int value) => value > 0 ? '+$value' : '$value';
}

/// La leyenda de la zona de clasificación: una barra verde como la de las filas y lo que significa.
class StandingsZoneLegend extends StatelessWidget {
  static const double _swatchWidth = 3;
  static const double _swatchHeight = 14;

  final int advancingRows;

  const StandingsZoneLegend({super.key, required this.advancingRows});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        children: [
          Container(width: _swatchWidth, height: _swatchHeight, color: palette.action),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              LocaleKeys.leagues_standings_zone_legend.tr(namedArgs: {'count': '$advancingRows'}),
              style: AppTextStyles.caption.copyWith(color: palette.ink3),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final double width;
  final bool isHighlighted;

  const _HeaderCell(this.text, {required this.width, this.isHighlighted = false});

  @override
  Widget build(BuildContext context) => SizedBox(width: width, child: _HeaderText(text, isHighlighted: isHighlighted));
}

class _HeaderText extends StatelessWidget {
  final String text;
  final bool isHighlighted;
  final TextAlign align;

  const _HeaderText(this.text, {this.isHighlighted = false, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Text(
      text,
      textAlign: align,
      maxLines: 1,
      style: AppTextStyles.overline.copyWith(color: isHighlighted ? palette.actionInk : palette.ink3),
    );
  }
}

class _DataCell extends StatelessWidget {
  final String text;
  final double width;
  final Color color;
  final bool isPoints;

  const _DataCell(this.text, {required this.width, required this.color, this.isPoints = false});

  @override
  Widget build(BuildContext context) {
    final base = isPoints ? AppTextStyles.cardTitle.copyWith(fontFamily: AppFonts.display) : AppTextStyles.secondary;
    return SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: base.copyWith(color: color, fontWeight: isPoints ? FontWeight.w800 : FontWeight.w500, fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    );
  }
}
