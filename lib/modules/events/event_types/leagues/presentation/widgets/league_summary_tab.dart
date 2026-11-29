import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/models/team_event_model.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/widgets/league_teams_grid.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/presentation/widgets/event_rules_card.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_row.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/section_header.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

/// Lo primero que se ve de un torneo: los partidos que vienen, cómo se juega y los equipos inscritos.
class LeagueSummaryTab extends StatelessWidget {
  static const double _skeletonHeight = 84;

  final EventModel event;

  /// Los próximos partidos ya elegidos (los pocos que caben en el resumen).
  final List<MatchModel> nextMatches;
  final List<TeamEventModel> teams;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onRetry;
  final String? myTeamId;
  final String Function(MatchModel match) homeNameOf;
  final String Function(MatchModel match) awayNameOf;
  final VoidCallback onSeeMatches;
  final void Function(MatchModel match) onOpenMatch;
  final void Function(TeamEventModel team) onOpenTeam;

  const LeagueSummaryTab({
    super.key,
    required this.event,
    required this.nextMatches,
    required this.teams,
    required this.isLoading,
    required this.hasError,
    required this.onRetry,
    required this.myTeamId,
    required this.homeNameOf,
    required this.awayNameOf,
    required this.onSeeMatches,
    required this.onOpenMatch,
    required this.onOpenTeam,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    if (hasError) return ErrorRetry(message: LocaleKeys.leagues_error_load_matches.tr(), onRetry: onRetry);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.listBottom),
      children: [
        SectionHeader(title: LocaleKeys.leagues_summary_next_matches.tr(), trailing: LocaleKeys.leagues_summary_see_matches.tr(), onTrailingTap: onSeeMatches),
        ..._buildNextMatches(context),
        const SizedBox(height: AppSpacing.lg),
        EventRulesCard(event: event),
        if (teams.isNotEmpty) ..._buildTeams(),
      ],
    );
  }

  List<Widget> _buildNextMatches(BuildContext context) {
    if (isLoading) return const [SkeletonBox(height: _skeletonHeight, radius: AppRadius.row)];
    if (nextMatches.isEmpty) {
      return [
        AppCard(child: Text(LocaleKeys.leagues_matches_empty_subtitle.tr(), style: AppTextStyles.body.copyWith(color: context.palette.ink2))),
      ];
    }
    return [
      for (final match in nextMatches) ...[
        MatchRow(match: match, homeName: homeNameOf(match), awayName: awayNameOf(match), myTeamId: myTeamId, onTap: () => onOpenMatch(match)),
        const SizedBox(height: AppSpacing.sm),
      ],
    ];
  }

  List<Widget> _buildTeams() {
    return [
      const SizedBox(height: AppSpacing.lg),
      SectionHeader(
        title: LocaleKeys.leagues_detail_tab_teams.tr(),
        action: Builder(
          builder: (context) => Text(
            LocaleKeys.leagues_summary_teams_count.tr(namedArgs: {'count': '${teams.length}'}),
            style: AppTextStyles.secondary.copyWith(color: context.palette.ink3, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      LeagueTeamsGrid(teams: teams, onOpen: onOpenTeam),
    ];
  }
}
