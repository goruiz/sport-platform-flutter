import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/initials_avatar.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Un jugador de la plantilla: su foto o iniciales, su nombre (con «Tú» si es quien mira), su correo y, si lo es, la insignia
/// de capitán.
class TeamPlayerRow extends StatelessWidget {
  static const double _avatarSize = 40;

  final PlayerModel player;
  final bool isMe;

  const TeamPlayerRow({super.key, required this.player, required this.isMe});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final name = player.fullName.trim().isEmpty ? player.email : player.fullName.trim();
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          InitialsAvatar(name: name, logoUrl: player.profilePhotoUrl, size: _avatarSize),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isMe ? '$name (${LocaleKeys.mobile_teams_you_tag.tr()})' : name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                if (player.email.isNotEmpty && player.email != name)
                  Text(player.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
              ],
            ),
          ),
          if (player.isCaptain) ...[
            const SizedBox(width: AppSpacing.sm),
            StatusPill(label: LocaleKeys.mobile_teams_captain.tr(), tone: StatusTone.warn),
          ],
        ],
      ),
    );
  }
}
