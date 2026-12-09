import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';

/// Los equipos de una categoría («Ver equipos»): activos primero, con la insignia de los que están desactivados.
class CategoryTeamsSheet extends StatelessWidget {
  final String categoryName;
  final List<TeamModel> teams;

  const CategoryTeamsSheet({super.key, required this.categoryName, required this.teams});

  static Future<void> show(BuildContext context, {required String categoryName, required List<TeamModel> teams}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CategoryTeamsSheet(categoryName: categoryName, teams: teams),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(categoryName, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink)),
          const SizedBox(height: AppSpacing.md),
          if (teams.isEmpty)
            Text(LocaleKeys.admin_categories_teams_empty.tr(), style: AppTextStyles.body.copyWith(color: palette.ink2))
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: teams.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (_, index) => _TeamRow(team: teams[index]),
              ),
            ),
        ],
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  final TeamModel team;

  const _TeamRow({required this.team});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isInactive = team.status == 'INACTIVE';
    return Row(
      children: [
        TeamCrest(name: team.name, logoUrl: team.logoUrl, size: AppSizes.crestRow),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(team.name, style: AppTextStyles.cardTitle.copyWith(color: palette.ink))),
        if (isInactive) StatusPill(label: LocaleKeys.admin_common_inactive.tr(), tone: StatusTone.mute),
      ],
    );
  }
}
