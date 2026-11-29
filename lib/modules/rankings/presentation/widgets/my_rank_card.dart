import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';
import 'package:sport_platform/modules/rankings/domain/leaderboards.dart';

/// «Tú estás en el puesto 3»: dónde está el propio jugador en el listado que mira, con lo que lleva y los partidos que
/// jugó. Va arriba del listado para no tener que buscarse en él.
class MyRankCard extends StatelessWidget {
  static const double _rankTile = 52;

  final int rank;
  final PlayerStatsModel stats;
  final LeaderboardKind kind;

  const MyRankCard({super.key, required this.rank, required this.stats, required this.kind});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.actionSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.action),
      ),
      child: Row(
        children: [
          Container(
            width: _rankTile,
            height: _rankTile,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: palette.action, borderRadius: BorderRadius.circular(AppRadius.compact)),
            child: Text('$rank', style: AppTextStyles.sectionTitle.copyWith(color: palette.onAction, fontSize: 24, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.rankings_your_rank.tr(namedArgs: {'rank': '$rank'}), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                Text(_detail, style: AppTextStyles.caption.copyWith(color: palette.ink2)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// «Goleadores: 3 · Partidos: 8»; sin los partidos si el backend no los manda.
  String get _detail {
    final value = '${kind.translationKey.tr()}: ${kind.valueOf(stats)}';
    if (stats.matchesPlayed == 0) return value;
    return '$value · ${LocaleKeys.rankings_my_stats_matches.tr()}: ${stats.matchesPlayed}';
  }
}
