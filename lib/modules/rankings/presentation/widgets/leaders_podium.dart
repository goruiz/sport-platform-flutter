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

/// Los tres primeros de un listado: el primero al centro y más grande, con el segundo a su izquierda y el tercero a su
/// derecha. Cada uno lleva el color de su medalla en el aro de su avatar y en la insignia con su puesto.
class LeadersPodium extends StatelessWidget {
  static const double _ringWidth = 3;
  static const double _ringGap = 2;

  /// Los que suben al podio, de más a menos (de uno a tres).
  final List<PlayerStatsModel> topPlayers;
  final LeaderboardKind kind;
  final String? highlightPlayerId;

  const LeadersPodium({super.key, required this.topPlayers, required this.kind, this.highlightPlayerId});

  /// Con tres, el primero va en medio; con menos, en el orden en que llegan.
  List<int> get _displayOrder => topPlayers.length == 3 ? const [1, 0, 2] : [for (var i = 0; i < topPlayers.length; i++) i];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [for (final index in _displayOrder) Expanded(child: _PodiumPlace(player: topPlayers[index], rank: index + 1, kind: kind, isMe: topPlayers[index].playerId == highlightPlayerId))],
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  final PlayerStatsModel player;
  final int rank;
  final LeaderboardKind kind;
  final bool isMe;

  const _PodiumPlace({required this.player, required this.rank, required this.kind, required this.isMe});

  bool get _isFirst => rank == 1;

  Color _medalColor(AppPalette palette) => switch (rank) {
        1 => palette.gold,
        2 => palette.silver,
        _ => palette.bronze,
      };

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final name = player.playerName ?? LocaleKeys.match_detail_unknown_player.tr();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildAvatar(palette, name),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isMe ? '$name (${LocaleKeys.rankings_you.tr()})' : name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.secondary.copyWith(color: palette.ink, fontWeight: FontWeight.w700),
          ),
          if (player.teamName != null)
            Text(player.teamName!, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
          const SizedBox(height: AppSpacing.xs),
          LeaderValue(player: player, kind: kind, fontSize: _isFirst ? 26 : 22),
        ],
      ),
    );
  }

  /// El avatar con el aro de su medalla y, en la esquina de abajo, su puesto en número: el color no va solo.
  Widget _buildAvatar(AppPalette palette, String name) {
    final size = _isFirst ? AppSizes.podiumAvatarFirst : AppSizes.podiumAvatar;
    final medal = _medalColor(palette);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(LeadersPodium._ringGap),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: medal, width: LeadersPodium._ringWidth)),
          child: InitialsAvatar(name: name, logoUrl: null, size: size),
        ),
        Positioned(
          right: -AppSpacing.xs,
          bottom: -AppSpacing.xs,
          child: Container(
            width: AppSizes.rankBadge,
            height: AppSizes.rankBadge,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: medal, shape: BoxShape.circle, border: Border.all(color: palette.bg, width: LeadersPodium._ringGap)),
            child: Text('$rank', style: AppTextStyles.micro.copyWith(color: palette.onMedal, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }
}
