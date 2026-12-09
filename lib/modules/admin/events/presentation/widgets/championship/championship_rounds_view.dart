import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_rules.dart';
import 'package:sport_platform/modules/admin/events/presentation/utils/admin_text_translation.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Los partidos de la liga, de los grupos o del suizo, una jornada o ronda cada vez. Abre en la próxima por jugar y vuelve a
/// ella cuando el campeonato cambia (se generó una ronda).
class ChampionshipRoundsView extends StatefulWidget {
  final ChampionshipModel championship;

  const ChampionshipRoundsView({super.key, required this.championship});

  @override
  State<ChampionshipRoundsView> createState() => _ChampionshipRoundsViewState();
}

class _ChampionshipRoundsViewState extends State<ChampionshipRoundsView> {
  late List<ChampionshipRoundModel> _rounds = listMatchdayRounds(widget.championship);
  late int _selectedIndex = findCurrentRoundIndex(_rounds);

  @override
  void didUpdateWidget(ChampionshipRoundsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.championship, widget.championship)) {
      _rounds = listMatchdayRounds(widget.championship);
      _selectedIndex = findCurrentRoundIndex(_rounds);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    if (_rounds.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Text(LocaleKeys.admin_championship_rounds_none.tr(), textAlign: TextAlign.center, style: AppTextStyles.body.copyWith(color: palette.ink2)),
      );
    }
    final matches = _rounds[_selectedIndex].ties.expand((tie) => tie.legs).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int>(
          key: ValueKey('$_selectedIndex-${_rounds.length}'),
          initialValue: _selectedIndex,
          isExpanded: true,
          decoration: AppInputDecoration.standard(LocaleKeys.admin_championship_rounds_select.tr()),
          items: [
            for (var index = 0; index < _rounds.length; index++)
              DropdownMenuItem(value: index, child: Text(describeRound(_rounds[index]).translate(), overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (index) => setState(() => _selectedIndex = index ?? _selectedIndex),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final leg in matches) ...[_LegRow(leg: leg, championship: widget.championship), const SizedBox(height: AppSpacing.sm)],
      ],
    );
  }
}

/// Un partido de la jornada: local, resultado y visitante, y debajo su fecha y su estado.
class _LegRow extends StatelessWidget {
  static const String _missingText = '—';
  static const double _scoreWidth = 64;

  final LegModel leg;
  final ChampionshipModel championship;

  const _LegRow({required this.leg, required this.championship});

  String _scoreText() {
    if (!leg.hasResult) return LocaleKeys.admin_championship_rounds_versus.tr();
    return '${leg.homeScore} - ${leg.awayScore}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final locale = context.locale.languageCode;
    final status = MatchStatus.fromApi(leg.status);
    final date = leg.matchDate;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.compact),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  championship.teamName(leg.homeTeamId) ?? _missingText,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(color: palette.ink, fontWeight: FontWeight.w600),
                ),
              ),
              SizedBox(
                width: _scoreWidth,
                child: Text(_scoreText(), textAlign: TextAlign.center, style: AppTextStyles.cardTitle.copyWith(color: leg.hasResult ? palette.ink : palette.ink3)),
              ),
              Expanded(
                child: Text(
                  championship.teamName(leg.awayTeamId) ?? _missingText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(color: palette.ink, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (leg.hasPenaltyShootout)
            Text(
              LocaleKeys.admin_championship_bracket_penalties_result.tr(namedArgs: {'score': '${leg.homePenaltyScore} – ${leg.awayPenaltyScore}'}),
              textAlign: TextAlign.center,
              style: AppTextStyles.footnote.copyWith(color: palette.ink3),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(date == null ? _missingText : DateFormat.yMMMd(locale).add_Hm().format(date), style: AppTextStyles.footnote.copyWith(color: palette.ink3)),
              ),
              if (leg.status != null)
                StatusPill(label: status == MatchStatus.unknown ? leg.status! : status.label.tr(), tone: status.tone),
            ],
          ),
        ],
      ),
    );
  }
}
