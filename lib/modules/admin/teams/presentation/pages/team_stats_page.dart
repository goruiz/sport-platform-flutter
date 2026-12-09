import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/teams/domain/player_ranking_rules.dart';
import 'package:sport_platform/modules/admin/teams/domain/stats_rules.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_stats_model.dart';
import 'package:sport_platform/modules/admin/teams/presentation/providers/team_matches_notifier.dart';
import 'package:sport_platform/modules/admin/teams/presentation/providers/team_ranking_notifier.dart';
import 'package:sport_platform/modules/admin/teams/presentation/providers/team_summary_notifier.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

class TeamStatsPage extends StatelessWidget {
  final TeamModel team;

  const TeamStatsPage({super.key, required this.team});

  @override
  Widget build(BuildContext context) {
    context.locale;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(
          children: [
            ScreenHeader(
              title: LocaleKeys.admin_teams_stats_title.tr(
                namedArgs: {'name': team.name},
              ),
              onBack: () => Navigator.of(context).maybePop(),
            ),
            TabBar(
              tabs: [
                Tab(text: LocaleKeys.admin_teams_stats_tabs_summary.tr()),
                Tab(text: LocaleKeys.admin_teams_stats_tabs_matches.tr()),
                Tab(text: LocaleKeys.admin_teams_stats_tabs_players.tr()),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _TeamSummaryTab(team: team),
                  _TeamMatchesTab(team: team),
                  _TeamPlayersTab(team: team),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamSummaryTab extends StatefulWidget {
  final TeamModel team;

  const _TeamSummaryTab({required this.team});

  @override
  State<_TeamSummaryTab> createState() => _TeamSummaryTabState();
}

class _TeamSummaryTabState extends State<_TeamSummaryTab> {
  late final _notifier = TeamSummaryNotifier(teamId: widget.team.id);

  @override
  void initState() {
    super.initState();
    _notifier.load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _notifier,
    builder: (_, _) => AdminAsyncBody(
      isLoading: _notifier.isLoading,
      errorMessage: _notifier.errorKey?.tr(),
      onRetry: _notifier.load,
      isEmpty: false,
      emptyState: const SizedBox.shrink(),
      child: _notifier.stats == null
          ? const SizedBox.shrink()
          : _buildStats(context, _notifier.stats!),
    ),
  );

  Widget _buildStats(BuildContext context, TeamStatsModel stats) {
    final tiles = buildTeamStatTiles(stats);
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        if (hasNoPlayedMatches(stats))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              LocaleKeys.admin_teams_stats_summary_no_activity.tr(),
              style: AppTextStyles.secondary.copyWith(color: palette.ink2),
            ),
          ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: (MediaQuery.sizeOf(context).width - AppSpacing.page * 2 - AppSpacing.sm) / 2,
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tile.key.labelKey.tr(),
                        style: AppTextStyles.caption.copyWith(color: palette.ink3),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        tile.value,
                        style: AppTextStyles.sectionTitle.copyWith(color: palette.inkOf(tile.key.tone)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TeamMatchesTab extends StatefulWidget {
  final TeamModel team;

  const _TeamMatchesTab({required this.team});

  @override
  State<_TeamMatchesTab> createState() => _TeamMatchesTabState();
}

class _TeamMatchesTabState extends State<_TeamMatchesTab> {
  late final _notifier = TeamMatchesNotifier(teamId: widget.team.id);

  @override
  void initState() {
    super.initState();
    _notifier.load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _notifier,
    builder: (_, _) {
      final page = _notifier.page;
      final isEmpty = page?.isEmpty ?? false;
      return Column(
        children: [
          Expanded(
            child: AdminAsyncBody(
              isLoading: _notifier.isChangingPage ? false : _notifier.isLoading,
              errorMessage: _notifier.errorKey?.tr(),
              onRetry: _notifier.load,
              isEmpty: isEmpty,
              emptyState: AdminAsyncBody.empty(
                icon: Icons.sports,
                title: LocaleKeys.admin_teams_stats_matches_empty.tr(),
                subtitle: LocaleKeys.admin_teams_stats_summary_hint.tr(),
              ),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  for (final match in page?.content ?? const [])
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              match.opponentName ??
                                  LocaleKeys.admin_teams_stats_matches_unknown_opponent.tr(),
                              style: AppTextStyles.cardTitle,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${DateFormatters.dateTime(match.matchDate)} · ${match.eventName ?? LocaleKeys.admin_teams_stats_matches_no_event.tr()}',
                              style: AppTextStyles.caption,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.xs,
                              children: [
                                StatusPill(
                                  label: TeamMatchSide.parse(match.side)?.translationKey.tr() ?? match.side,
                                  tone: StatusTone.info,
                                ),
                                if (match.result != null)
                                  StatusPill(
                                    label: TeamMatchResult.parse(match.result)?.translationKey.tr() ?? match.result!,
                                    tone: TeamMatchResult.parse(match.result)?.tone ?? StatusTone.mute,
                                  ),
                                StatusPill(
                                  label: TeamMatchStatus.parse(match.status)?.translationKey.tr() ?? match.status,
                                  tone: StatusTone.mute,
                                ),
                              ],
                            ),
                            if (describeTeamScore(match) != null)
                              Padding(
                                padding: const EdgeInsets.only(top: AppSpacing.sm),
                                child: Text(
                                  describeTeamScore(match)!,
                                  style: AppTextStyles.sectionTitle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (page != null && page.totalElements > 0)
            AdminPaginationBar(
              firstNumber: page.firstNumber,
              lastNumber: page.lastNumber,
              total: page.totalElements,
              hasPrevious: page.hasPrevious,
              hasNext: page.hasNext,
              isBusy: _notifier.isChangingPage,
              onPrevious: _notifier.goToPrevious,
              onNext: _notifier.goToNext,
            ),
        ],
      );
    },
  );
}

class _TeamPlayersTab extends StatefulWidget {
  final TeamModel team;

  const _TeamPlayersTab({required this.team});

  @override
  State<_TeamPlayersTab> createState() => _TeamPlayersTabState();
}

class _TeamPlayersTabState extends State<_TeamPlayersTab> {
  late final _notifier = TeamRankingNotifier(teamId: widget.team.id);

  @override
  void initState() {
    super.initState();
    _notifier.load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _notifier,
    builder: (_, _) => AdminAsyncBody(
      isLoading: _notifier.isLoading,
      errorMessage: _notifier.errorKey?.tr(),
      onRetry: _notifier.load,
      isEmpty: !_notifier.hasPlayers,
      emptyState: AdminAsyncBody.empty(
        icon: Icons.leaderboard_outlined,
        title: LocaleKeys.admin_teams_stats_players_empty.tr(),
        subtitle: LocaleKeys.admin_teams_stats_players_matches_hint.tr(),
      ),
      child: _buildRanking(context),
    ),
  );

  Widget _buildRanking(BuildContext context) {
    final palette = context.palette;
    final players = _notifier.ranking;
    final compared = _notifier.comparedPlayers;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        DropdownButtonFormField<TeamPlayerMetric>(
          initialValue: _notifier.metric,
          decoration: InputDecoration(
            labelText: LocaleKeys.admin_teams_stats_players_sort_by.tr(),
          ),
          items: [
            for (final metric in TeamPlayerMetric.values)
              DropdownMenuItem(
                value: metric,
                child: Text(metric.labelKey.tr()),
              ),
          ],
          onChanged: (metric) {
            if (metric != null) _notifier.sortBy(metric);
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          LocaleKeys.admin_teams_stats_players_compare_hint.tr(),
          style: AppTextStyles.caption.copyWith(color: palette.ink3),
        ),
        for (final ranked in players)
          CheckboxListTile(
            value: _notifier.comparedIds.contains(ranked.player.playerId),
            onChanged: (selected) {
              if (selected == true && !_notifier.canCompareMore) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      LocaleKeys.admin_teams_stats_players_comparison_hint.tr(),
                    ),
                  ),
                );
              } else {
                _notifier.toggleCompared(ranked.player.playerId);
              }
            },
            title: Text(
              ranked.player.playerName ??
                  LocaleKeys.admin_teams_stats_players_unknown_player.tr(),
            ),
            subtitle: ranked.player.onRoster
                ? null
                : Text(LocaleKeys.admin_teams_stats_players_left_team.tr()),
            secondary: Text(
              '${ranked.position}',
              style: AppTextStyles.cardTitle,
            ),
            controlAffinity: ListTileControlAffinity.trailing,
            dense: true,
            contentPadding: EdgeInsets.zero,
            activeColor: palette.action,
            selected: _notifier.comparedIds.contains(ranked.player.playerId),
          ),
        if (compared.isNotEmpty) ...[
          const Divider(),
          Row(
            children: [
              Expanded(
                child: Text(
                  LocaleKeys.admin_teams_stats_players_comparison_title.tr(),
                  style: AppTextStyles.cardTitle,
                ),
              ),
              TextButton(
                onPressed: _notifier.clearComparison,
                child: Text(
                  LocaleKeys.admin_teams_stats_players_clear_comparison.tr(),
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Expanded(flex: 2, child: SizedBox.shrink()),
              for (final player in compared)
                Expanded(
                  child: Text(
                    player.playerName ??
                        LocaleKeys.admin_teams_stats_players_unknown_player
                            .tr(),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ),
            ],
          ),
          for (final row in buildComparison(compared))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      row.metric.labelKey.tr(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  for (final cell in row.cells)
                    Expanded(
                      child: Text(
                        '${cell.value}',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.secondary.copyWith(
                          color: cell.isBest ? palette.actionInk : palette.ink2,
                          fontWeight: cell.isBest
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
