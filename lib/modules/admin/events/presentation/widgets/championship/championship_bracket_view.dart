import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_rules.dart';
import 'package:sport_platform/modules/admin/events/presentation/utils/admin_text_translation.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/championship/championship_tie_card.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/championship_phase.dart';

/// Las rondas de eliminación: la llave como una columna por ronda, hasta la final (las rondas que aún no se generaron salen
/// como huecos «Por definir», para ver el camino) y la doble eliminación como su lista de rondas. La llave se desplaza a un
/// lado: en un teléfono caben dos columnas a la vez.
class ChampionshipBracketView extends StatelessWidget {
  static const double _columnWidth = 264;

  final ChampionshipModel championship;
  final bool isBusy;
  final void Function(String matchId, String teamId) onAdvancingTeamChosen;

  const ChampionshipBracketView({super.key, required this.championship, required this.isBusy, required this.onAdvancingTeamChosen});

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasPhase(championship, ChampionshipPhase.knockout)) _buildKnockout(context),
        if (hasPhase(championship, ChampionshipPhase.doubleElimination)) _buildDoubleElimination(context),
      ],
    );
  }

  Widget _buildKnockout(BuildContext context) {
    final columns = buildKnockoutColumns(championship);
    if (columns.isEmpty) return const _NotStarted();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final column in columns) ...[
            SizedBox(width: _columnWidth, child: _buildColumn(context, column)),
            const SizedBox(width: AppSpacing.md),
          ],
        ],
      ),
    );
  }

  Widget _buildColumn(BuildContext context, KnockoutColumn column) {
    final thirdPlace = column.thirdPlace;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RoundTitle(column.label.translate()),
        for (final tie in column.ties) ...[_buildTie(tie), const SizedBox(height: AppSpacing.md)],
        for (var slot = 0; slot < column.missingTies; slot++) ...[const _TiePlaceholder(), const SizedBox(height: AppSpacing.md)],
        if (thirdPlace != null) _buildTie(thirdPlace),
      ],
    );
  }

  Widget _buildDoubleElimination(BuildContext context) {
    final rounds = listDoubleEliminationRounds(championship);
    if (rounds.isEmpty) return const _NotStarted();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final round in rounds) ...[
          _RoundTitle(describeRound(round).translate()),
          for (final tie in round.ties) ...[_buildTie(tie), const SizedBox(height: AppSpacing.md)],
        ],
      ],
    );
  }

  Widget _buildTie(TieModel tie) => ChampionshipTieCard(
        tie: tie,
        championship: championship,
        isBusy: isBusy,
        onAdvancingTeamChosen: onAdvancingTeamChosen,
      );
}

class _RoundTitle extends StatelessWidget {
  final String text;

  const _RoundTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Text(text, style: AppTextStyles.sectionTitle.copyWith(color: context.palette.ink)),
      );
}

/// El lugar de un cruce que todavía no existe.
class _TiePlaceholder extends StatelessWidget {
  const _TiePlaceholder();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.surface2,
        borderRadius: BorderRadius.circular(AppRadius.compact),
        border: Border.all(color: palette.line),
      ),
      child: Text(LocaleKeys.admin_championship_bracket_to_be_defined.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink3)),
    );
  }
}

class _NotStarted extends StatelessWidget {
  const _NotStarted();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Text(
          LocaleKeys.admin_championship_bracket_not_started.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: context.palette.ink2),
        ),
      );
}
