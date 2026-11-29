import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_colors.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';
import 'package:sport_platform/modules/rankings/domain/leaderboards.dart';
import 'package:sport_platform/shared/widgets/card_glyph.dart';

/// Lo que cuenta un jugador en el listado: el número de goles o asistencias, o sus tarjetas dibujadas con su cuenta.
class LeaderValue extends StatelessWidget {
  final PlayerStatsModel player;
  final LeaderboardKind kind;

  /// El tamaño del número; el podio lo pide más grande que la lista.
  final double fontSize;

  const LeaderValue({super.key, required this.player, required this.kind, this.fontSize = 20});

  @override
  Widget build(BuildContext context) {
    if (kind != LeaderboardKind.cards) return _number(context, kind.valueOf(player), context.palette.actionInk);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (player.yellowCards > 0) _cardCount(context, player.yellowCards, AppColors.cardYellow),
        if (player.yellowCards > 0 && player.redCards > 0) const SizedBox(width: AppSpacing.sm),
        if (player.redCards > 0) _cardCount(context, player.redCards, AppColors.cardRed),
      ],
    );
  }

  Widget _number(BuildContext context, int value, Color color) {
    return Text('$value', style: AppTextStyles.sectionTitle.copyWith(color: color, fontSize: fontSize, fontWeight: FontWeight.w800));
  }

  /// La tarjeta con forma de tarjeta, y a su lado cuántas.
  Widget _cardCount(BuildContext context, int count, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CardGlyph(color: color),
        const SizedBox(width: AppSpacing.xs),
        _number(context, count, context.palette.ink),
      ],
    );
  }
}
