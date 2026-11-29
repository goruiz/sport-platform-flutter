import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';
import 'package:sport_platform/modules/rankings/domain/leaderboards.dart';
import 'package:sport_platform/modules/rankings/presentation/widgets/leader_value.dart';
import 'package:sport_platform/shared/widgets/initials_avatar.dart';

/// Una fila del listado a partir del cuarto puesto: su puesto, el jugador con su equipo y lo que cuenta. La del propio
/// jugador va resaltada y dice «(Tú)».
class LeaderRow extends StatelessWidget {
  static const double _rankColumn = 28;

  final int rank;
  final PlayerStatsModel player;
  final LeaderboardKind kind;
  final bool isMe;

  const LeaderRow({super.key, required this.rank, required this.player, required this.kind, required this.isMe});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final name = player.playerName ?? LocaleKeys.match_detail_unknown_player.tr();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: isMe ? palette.actionSoft : palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.compact),
        border: Border.all(color: isMe ? palette.action : palette.line),
      ),
      child: Row(
        children: [
          SizedBox(width: _rankColumn, child: Text('$rank', style: AppTextStyles.cardTitle.copyWith(color: palette.ink2))),
          InitialsAvatar(name: name, size: AppSizes.leaderAvatar),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isMe ? '$name (${LocaleKeys.rankings_you.tr()})' : name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                if (player.teamName != null)
                  Text(player.teamName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          LeaderValue(player: player, kind: kind),
        ],
      ),
    );
  }
}
