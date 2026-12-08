import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/modules/matches/domain/match_rules.dart';
import 'package:sport_platform/shared/enums/match_result.dart';
import 'package:sport_platform/shared/widgets/form_chip.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';

/// Una fila de partido en una lista: a la izquierda cuándo (la hora y, si cuenta, «En vivo», «Final» u «Hoy»), en medio los
/// dos equipos uno sobre otro con su escudo, y a la derecha el resultado, con la G, E o P cuando juega el equipo de la
/// persona, o una flecha si aún no se juega. El equipo que perdió un partido jugado se atenúa.
class MatchRow extends StatelessWidget {
  final MatchModel match;
  final String homeName;
  final String awayName;

  /// El equipo del jugador: si juega este partido, la fila dice cómo le fue (G, E o P).
  final String? myTeamId;

  /// Dice «Voy» en lugar de la flecha: el jugador confirmó que asiste.
  final bool isConfirmed;
  final VoidCallback? onTap;

  /// El reloj; solo para decidir si el partido es hoy. Por defecto, el del sistema.
  final DateTime? now;

  const MatchRow({
    super.key,
    required this.match,
    required this.homeName,
    required this.awayName,
    this.myTeamId,
    this.isConfirmed = false,
    this.onTap,
    this.now,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final phase = matchRowPhaseOf(match);
    // Solo un partido terminado atenúa al que perdió: uno en vivo todavía puede cambiar.
    final losingSide = phase == MatchRowPhase.finished ? losingSideOf(match) : null;
    final result = myTeamId == null ? null : resultFor(myTeamId!, match);
    final radius = BorderRadius.circular(AppRadius.row);
    return Semantics(
      button: onTap != null,
      label: _semanticLabel(phase),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: radius,
            border: Border.all(color: palette.line),
            boxShadow: palette.shadowSmall,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.control, AppSpacing.md),
                child: Row(
                  children: [
                    SizedBox(width: AppSizes.matchTimeColumn, child: _WhenColumn(match: match, phase: phase, now: now ?? DateTime.now())),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        children: [
                          _TeamLine(
                            name: homeName,
                            score: match.homeScore,
                            penaltyScore: match.homePenaltyScore,
                            isDimmed: losingSide == MatchSide.home,
                            showScore: phase != MatchRowPhase.upcoming,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _TeamLine(
                            name: awayName,
                            score: match.awayScore,
                            penaltyScore: match.awayPenaltyScore,
                            isDimmed: losingSide == MatchSide.away,
                            showScore: phase != MatchRowPhase.upcoming,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _Trailing(phase: phase, result: result, isConfirmed: isConfirmed),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Lo que lee un lector de pantalla: los equipos, el marcador o la hora y en qué momento está.
  String _semanticLabel(MatchRowPhase phase) {
    final teams = '$homeName – $awayName';
    final shootout = penaltyShootoutOf(match);
    final shootoutText = shootout == null ? '' : ' (${shootout.key.tr(namedArgs: shootout.args)})';
    return switch (phase) {
      MatchRowPhase.upcoming => '$teams, ${DateFormatters.time(match.matchDate)}',
      MatchRowPhase.live => '$teams, ${match.homeScore ?? 0} – ${match.awayScore ?? 0}, ${LocaleKeys.leagues_match_status_in_progress.tr()}',
      MatchRowPhase.finished => '$teams, ${match.homeScore} – ${match.awayScore}$shootoutText, ${LocaleKeys.match_row_final.tr()}',
    };
  }
}

/// La columna de la izquierda: la hora y, debajo, qué momento es.
class _WhenColumn extends StatelessWidget {
  final MatchModel match;
  final MatchRowPhase phase;
  final DateTime now;

  const _WhenColumn({required this.match, required this.phase, required this.now});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isLive = phase == MatchRowPhase.live;
    final caption = switch (phase) {
      MatchRowPhase.live => LocaleKeys.leagues_match_status_in_progress.tr(),
      MatchRowPhase.finished => LocaleKeys.match_row_final.tr(),
      MatchRowPhase.upcoming => isMatchToday(match, now) ? LocaleKeys.common_today.tr() : null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormatters.time(match.matchDate),
          style: AppTextStyles.cardTitle.copyWith(
            fontFamily: AppFonts.display,
            fontWeight: FontWeight.w700,
            color: isLive ? palette.liveInk : palette.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (caption != null)
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.footnote.copyWith(color: isLive ? palette.liveInk : palette.ink3, fontWeight: FontWeight.w600),
          ),
      ],
    );
  }
}

/// Un equipo de la fila: su escudo, su nombre (hasta dos líneas) y, si ya hay marcador, sus goles a la derecha, con sus
/// penales entre paréntesis delante cuando el partido se definió en una tanda.
class _TeamLine extends StatelessWidget {
  static const double _scoreWidth = 24;

  final String name;
  final int? score;
  final int? penaltyScore;
  final bool isDimmed;
  final bool showScore;

  const _TeamLine({required this.name, required this.score, required this.penaltyScore, required this.isDimmed, required this.showScore});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = isDimmed ? palette.ink3 : palette.ink;
    final weight = isDimmed ? FontWeight.w500 : FontWeight.w600;
    return Row(
      children: [
        TeamCrest(name: name, size: AppSizes.crestRow),
        const SizedBox(width: AppSpacing.snug),
        Expanded(
          child: Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(color: color, fontWeight: weight, height: 1.15),
          ),
        ),
        if (showScore && penaltyScore != null) ...[
          Text(
            '($penaltyScore)',
            style: AppTextStyles.secondary.copyWith(color: palette.ink3, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        if (showScore)
          SizedBox(
            width: _scoreWidth,
            child: Text(
              '${score ?? 0}',
              textAlign: TextAlign.end,
              style: AppTextStyles.sectionTitle.copyWith(
                color: color,
                fontWeight: isDimmed ? FontWeight.w500 : FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}

/// Lo de la derecha: cómo le fue al equipo de la persona, «Voy» o la flecha de que se puede abrir.
class _Trailing extends StatelessWidget {
  final MatchRowPhase phase;
  final MatchResult? result;
  final bool isConfirmed;

  const _Trailing({required this.phase, required this.result, required this.isConfirmed});

  @override
  Widget build(BuildContext context) {
    final resultOfMyTeam = result;
    if (phase != MatchRowPhase.upcoming) {
      return resultOfMyTeam == null ? const SizedBox.shrink() : FormChip(result: resultOfMyTeam);
    }
    if (isConfirmed) {
      return StatusPill(label: LocaleKeys.match_detail_attendance_confirm.tr(), tone: StatusTone.ok);
    }
    return Icon(Icons.chevron_right, size: 18, color: context.palette.ink3);
  }
}
