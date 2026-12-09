import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_rules.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/match_stage.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Un cruce de una eliminatoria: los dos equipos con sus goles (sumados si se juega a ida y vuelta), los partidos que hay
/// detrás y, si terminó empatado, un botón por equipo para decir cuál avanza.
class ChampionshipTieCard extends StatelessWidget {
  final TieModel tie;
  final ChampionshipModel championship;

  /// Una acción está en vuelo: los botones esperan.
  final bool isBusy;

  /// El administrador eligió qué equipo avanza; [matchId] es el partido que cierra el cruce.
  final void Function(String matchId, String teamId) onAdvancingTeamChosen;

  const ChampionshipTieCard({
    super.key,
    required this.tie,
    required this.championship,
    required this.isBusy,
    required this.onAdvancingTeamChosen,
  });

  /// Las etapas que merecen una etiqueta sobre el cruce; la eliminatoria normal la nombra su columna.
  static String? _stageLabelKey(MatchStage? stage) => switch (stage) {
        MatchStage.thirdPlace => LocaleKeys.admin_championship_bracket_third_place,
        MatchStage.winners => LocaleKeys.admin_championship_bracket_winners,
        MatchStage.losers => LocaleKeys.admin_championship_bracket_losers,
        MatchStage.grandFinal => LocaleKeys.admin_championship_bracket_grand_final,
        _ => null,
      };

  String _nameOf(String? teamId) => championship.teamName(teamId) ?? LocaleKeys.admin_championship_bracket_to_be_defined.tr();

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final stageKey = _stageLabelKey(tie.stage);
    final teamBId = tie.teamBId;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.compact),
        border: Border.all(color: tie.needsTiebreak ? palette.warn : palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (stageKey != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Align(alignment: Alignment.centerLeft, child: StatusPill(label: stageKey.tr(), tone: StatusTone.mute)),
            ),
          _TeamLine(name: _nameOf(tie.teamAId), goals: tie.hasResult ? tie.teamAGoals : null, isWinner: _isWinner(tie.teamAId)),
          const SizedBox(height: AppSpacing.xs),
          if (tie.bye)
            Text(LocaleKeys.admin_championship_bracket_bye.tr(), style: AppTextStyles.footnote.copyWith(color: palette.ink3, fontStyle: FontStyle.italic))
          else
            _TeamLine(name: _nameOf(teamBId), goals: tie.hasResult ? tie.teamBGoals : null, isWinner: _isWinner(teamBId)),
          if (!tie.bye && tie.legs.isNotEmpty) _Legs(tie: tie, championship: championship),
          if (tie.needsTiebreak) _TiebreakChoice(tie: tie, isBusy: isBusy, nameOf: _nameOf, onChosen: onAdvancingTeamChosen),
        ],
      ),
    );
  }

  bool _isWinner(String? teamId) => teamId != null && tie.winnerTeamId == teamId;
}

class _TeamLine extends StatelessWidget {
  final String name;

  /// Los goles del equipo; null mientras ningún partido del cruce tiene resultado (no son 0-0: se desconocen).
  final int? goals;
  final bool isWinner;

  const _TeamLine({required this.name, required this.goals, required this.isWinner});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = AppTextStyles.body.copyWith(color: isWinner ? palette.actionInk : palette.ink, fontWeight: isWinner ? FontWeight.w700 : FontWeight.w500);
    return Row(
      children: [
        Expanded(child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: style)),
        const SizedBox(width: AppSpacing.sm),
        Text(goals == null ? '–' : '$goals', style: style),
      ],
    );
  }
}

/// Los partidos del cruce: con ida y vuelta, el resultado de cada uno; siempre los penales y la fecha.
class _Legs extends StatelessWidget {
  final TieModel tie;
  final ChampionshipModel championship;

  const _Legs({required this.tie, required this.championship});

  String _legResult(LegModel leg) {
    final home = championship.teamName(leg.homeTeamId) ?? LocaleKeys.admin_championship_bracket_to_be_defined.tr();
    final away = championship.teamName(leg.awayTeamId) ?? LocaleKeys.admin_championship_bracket_to_be_defined.tr();
    return leg.hasResult ? '$home ${leg.homeScore} - ${leg.awayScore} $away' : '$home - $away';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final locale = context.locale.languageCode;
    final style = AppTextStyles.footnote.copyWith(color: palette.ink3);
    final showsLegResults = tie.legs.length > 1;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final leg in tie.legs) ...[
            if (showsLegResults)
              Text(
                '${LocaleKeys.admin_championship_bracket_leg.tr(namedArgs: {'leg': '${leg.legNumber ?? 1}'})}: ${_legResult(leg)}',
                style: style.copyWith(fontWeight: FontWeight.w600),
              ),
            if (leg.hasPenaltyShootout)
              Text(LocaleKeys.admin_championship_bracket_penalties_result.tr(namedArgs: {'score': '${leg.homePenaltyScore} – ${leg.awayPenaltyScore}'}), style: style),
            if (leg.matchDate != null) Text(DateFormat.yMMMd(locale).add_Hm().format(leg.matchDate!), style: style),
          ],
        ],
      ),
    );
  }
}

/// «Empate global: ¿qué equipo avanza?» con un botón por equipo; el elegido se registra en el partido que cierra el cruce.
class _TiebreakChoice extends StatelessWidget {
  final TieModel tie;
  final bool isBusy;
  final String Function(String? teamId) nameOf;
  final void Function(String matchId, String teamId) onChosen;

  const _TiebreakChoice({required this.tie, required this.isBusy, required this.nameOf, required this.onChosen});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final teamAId = tie.teamAId;
    final teamBId = tie.teamBId;
    if (tie.legs.isEmpty || teamAId == null) return const SizedBox.shrink();
    final decidingMatchId = findDecidingLeg(tie).matchId;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.admin_championship_bracket_choose_advancing.tr(), style: AppTextStyles.secondary.copyWith(color: palette.warnInk, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm),
          for (final teamId in [teamAId, ?teamBId]) ...[
            OutlinedButton(
              onPressed: isBusy ? null : () => onChosen(decidingMatchId, teamId),
              child: Text(nameOf(teamId), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}
