import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/teams/domain/team_roster.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';

/// La tarjeta del equipo elegido: su escudo, su nombre, quién es su capitán (o que lo es la persona) y cuántos jugadores tiene.
class TeamHeaderCard extends StatelessWidget {
  static const double _crestSize = 68;

  final TeamRoster roster;

  const TeamHeaderCard({super.key, required this.roster});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final captainLine = _captainLine();
    return AppCard(
      child: Row(
        children: [
          TeamCrest(name: roster.team.name, logoUrl: roster.team.logoUrl, size: _crestSize),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(roster.team.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: 22)),
                ),
                if (captainLine != null) Text(captainLine, style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
                Text(
                  LocaleKeys.mobile_teams_players_count.tr(namedArgs: {'count': '${roster.members.length}'}),
                  style: AppTextStyles.secondary.copyWith(color: palette.ink3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// «Eres el capitán», «Capitán: Diego Salas» o nada si el equipo no tiene capitán que se vea.
  String? _captainLine() {
    if (roster.isCaptain) return LocaleKeys.mobile_teams_you_captain.tr();
    final name = roster.captain?.fullName.trim() ?? '';
    return name.isEmpty ? null : LocaleKeys.mobile_teams_captain_line.tr(namedArgs: {'name': name});
  }
}
