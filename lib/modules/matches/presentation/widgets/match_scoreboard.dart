import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/shared/enums/match_status.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';

/// El «marcador» de un partido: el escudo y el nombre de cada equipo y, en medio, lo que más importa en ese momento: el
/// resultado si ya se jugó, la hora si aún no, o «VS» si el partido no tiene fecha firme. En grande ([large]) es el de la
/// cabecera verde de un partido; en pequeño, el de la entrada del próximo partido.
class MatchScoreboard extends StatelessWidget {
  static const double _centerWidth = 96;
  static const double _largeCenterWidth = 118;

  final MatchModel match;
  final String homeName;
  final String awayName;

  /// El de la cabecera de un partido: escudos y marcador más grandes.
  final bool large;

  /// Sobre una cabecera verde el texto es claro.
  final bool onHero;

  /// Escribe el día («Hoy», «mié, 12 nov») bajo el marcador o la hora. Se apaga cuando la lista ya agrupa por día.
  final bool showDay;

  /// La pastilla que va sobre el marcador (en vivo, finalizado, cuánto falta); sin ella, un partido en vivo lleva la suya debajo.
  final Widget? statusPill;

  const MatchScoreboard({
    super.key,
    required this.match,
    required this.homeName,
    required this.awayName,
    this.large = false,
    this.onHero = false,
    this.showDay = true,
    this.statusPill,
  });

  /// Un partido aplazado, suspendido o cancelado no tiene una hora en la que fiarse: se muestra «VS».
  static bool hasFirmSchedule(MatchStatus status) => switch (status) {
        MatchStatus.postponed || MatchStatus.suspended || MatchStatus.cancelled => false,
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final crestSize = large ? AppSizes.crestHeader : AppSizes.crestTicket;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _TeamColumn(name: homeName, crestSize: crestSize, onHero: onHero)),
        SizedBox(
          width: large ? _largeCenterWidth : _centerWidth,
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: _Center(match: match, large: large, onHero: onHero, showDay: showDay, statusPill: statusPill),
          ),
        ),
        Expanded(child: _TeamColumn(name: awayName, crestSize: crestSize, onHero: onHero)),
      ],
    );
  }
}

class _Center extends StatelessWidget {
  /// «VS» se escribe más chico que la hora o el marcador.
  static const double _versusScale = 0.6;

  final MatchModel match;
  final bool large;
  final bool onHero;
  final bool showDay;
  final Widget? statusPill;

  const _Center({required this.match, required this.large, required this.onHero, required this.showDay, required this.statusPill});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final mainColor = onHero ? palette.onHero : palette.ink;
    final secondaryColor = onHero ? palette.onHero2 : palette.ink3;
    final mainStyle = (large ? AppTextStyles.scoreLarge : AppTextStyles.score).copyWith(color: mainColor);
    final hasFirmSchedule = MatchScoreboard.hasFirmSchedule(match.status);
    final shootout = penaltyShootoutOf(match);
    return Column(
      children: [
        if (statusPill != null) ...[statusPill!, const SizedBox(height: AppSpacing.sm)],
        FittedBox(fit: BoxFit.scaleDown, child: _mainLabel(context, mainStyle, hasFirmSchedule)),
        if (shootout != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            shootout.key.tr(namedArgs: shootout.args),
            textAlign: TextAlign.center,
            style: AppTextStyles.footnote.copyWith(color: secondaryColor, fontWeight: FontWeight.w600),
          ),
        ],
        if (showDay && hasFirmSchedule) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            DateFormatters.friendlyDay(match.matchDate, context.locale.languageCode),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.footnote.copyWith(color: secondaryColor, fontWeight: FontWeight.w600),
          ),
        ],
        if (statusPill == null && match.status == MatchStatus.inProgress) ...[
          const SizedBox(height: AppSpacing.sm),
          StatusPill.forMatch(match.status, onHero: onHero),
        ],
      ],
    );
  }

  Widget _mainLabel(BuildContext context, TextStyle style, bool hasFirmSchedule) {
    if (match.hasScore) return Text('${match.homeScore} – ${match.awayScore}', style: style);
    if (hasFirmSchedule) return Text(DateFormatters.time(match.matchDate), style: style);
    return Text('VS', style: style.copyWith(fontSize: (style.fontSize ?? 0) * _versusScale, color: onHero ? context.palette.onHero2 : context.palette.ink2));
  }
}

class _TeamColumn extends StatelessWidget {
  final String name;
  final double crestSize;
  final bool onHero;

  const _TeamColumn({required this.name, required this.crestSize, required this.onHero});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        TeamCrest(name: name, size: crestSize),
        const SizedBox(height: AppSpacing.sm),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.cardTitle.copyWith(color: onHero ? palette.onHero : palette.ink, fontSize: 14, height: 1.2),
        ),
      ],
    );
  }
}
