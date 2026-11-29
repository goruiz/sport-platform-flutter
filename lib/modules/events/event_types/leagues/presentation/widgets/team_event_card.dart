import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/models/team_event_model.dart';
import 'package:sport_platform/shared/widgets/initials_avatar.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

class TeamEventCard extends StatelessWidget {
  final TeamEventModel team;

  /// Abre el detalle del equipo en el evento (balance, partidos, goleadores…). Con él la tarjeta se puede tocar.
  final VoidCallback? onOpen;

  const TeamEventCard({
    super.key,
    required this.team,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.tight),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.compact),
        border: Border.all(color: context.palette.line),
      ),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(AppRadius.compact),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              InitialsAvatar(name: team.teamName, size: 42),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.teamName,
                      style: TextStyle(
                        color: context.palette.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (onOpen != null) ...[
                      const SizedBox(height: AppSpacing.hairline),
                      Text(
                        LocaleKeys.leagues_team_detail_tap_hint.tr(),
                        style: AppTextStyles.footnote.copyWith(color: context.palette.ink3),
                      ),
                    ],
                  ],
                ),
              ),
              if (onOpen != null)
                Icon(Icons.chevron_right, color: context.palette.ink3),
            ],
          ),
        ),
      ),
    );
  }
}
