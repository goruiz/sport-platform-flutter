import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/match_stage.dart';
import 'package:sport_platform/modules/events/shared/presentation/utils/championship_labels.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// Una ronda de la llave (Final, Semifinales…) con sus cruces.
class ChampionshipRoundCard extends StatelessWidget {
  final ChampionshipRoundModel round;
  final ChampionshipModel championship;

  const ChampionshipRoundCard({
    super.key,
    required this.round,
    required this.championship,
  });

  @override
  Widget build(BuildContext context) {
    final title = describeRound(round);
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
        ...round.ties.map((tie) => _TieTile(tie: tie, championship: championship)),
      ],
    );
  }
}

class _TieTile extends StatelessWidget {
  final TieModel tie;
  final ChampionshipModel championship;

  const _TieTile({required this.tie, required this.championship});

  // Las etapas que merecen una etiqueta propia sobre el cruce; la eliminatoria normal no la necesita.
  static const _labelledStages = {
    MatchStage.thirdPlace,
    MatchStage.grandFinal,
    MatchStage.winners,
    MatchStage.losers,
  };

  @override
  Widget build(BuildContext context) {
    final stage = tie.stage;
    final shootout = tie.penaltyShootout;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.compact),
        border: Border.all(color: context.palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stage != null && _labelledStages.contains(stage)) ...[
            Text(
              stage.translationKey.tr(),
              style: TextStyle(
                color: context.palette.actionInk,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
          ],
          _TeamLine(
            name: _nameOf(tie.teamAId),
            goals: tie.hasResult ? tie.teamAGoals : null,
            penalties: shootout?.teamA,
            isWinner: tie.winnerTeamId != null && tie.winnerTeamId == tie.teamAId,
          ),
          const SizedBox(height: AppSpacing.tight),
          if (tie.bye)
            Text(
              LocaleKeys.championship_bye.tr(),
              style: TextStyle(
                color: context.palette.ink2,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            )
          else
            _TeamLine(
              name: _nameOf(tie.teamBId),
              goals: tie.hasResult ? tie.teamBGoals : null,
              penalties: shootout?.teamB,
              isWinner: tie.winnerTeamId != null && tie.winnerTeamId == tie.teamBId,
            ),
          if (tie.needsTiebreak) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              LocaleKeys.championship_needs_tiebreak.tr(),
              style: TextStyle(color: context.palette.warnInk, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  String _nameOf(String? teamId) =>
      championship.teamName(teamId) ?? LocaleKeys.championship_tbd.tr();
}

class _TeamLine extends StatelessWidget {
  final String name;
  final int? goals;

  /// Sus penales si el cruce se definió en una tanda; se escriben entre paréntesis delante de los goles.
  final int? penalties;
  final bool isWinner;

  const _TeamLine({required this.name, required this.goals, required this.penalties, required this.isWinner});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isWinner ? context.palette.actionInk : context.palette.ink,
              fontSize: 14,
              fontWeight: isWinner ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
        if (isWinner)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Icon(Icons.check_circle, size: 16, color: context.palette.actionInk),
          ),
        if (goals != null && penalties != null)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: Text('($penalties)', style: TextStyle(color: context.palette.ink3, fontSize: 13)),
          ),
        if (goals != null)
          Text(
            '$goals',
            style: TextStyle(
              color: isWinner ? context.palette.actionInk : context.palette.ink,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
      ],
    );
  }
}
