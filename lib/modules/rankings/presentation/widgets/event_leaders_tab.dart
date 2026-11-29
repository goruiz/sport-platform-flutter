import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/modules/rankings/data/datasource/player_stats_service.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';
import 'package:sport_platform/modules/rankings/domain/leaderboards.dart';
import 'package:sport_platform/modules/rankings/presentation/widgets/leader_row.dart';
import 'package:sport_platform/modules/rankings/presentation/widgets/leaders_podium.dart';
import 'package:sport_platform/modules/rankings/presentation/widgets/my_rank_card.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/filter_chips.dart';
import 'package:sport_platform/shared/widgets/scope_segmented.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

/// Los líderes de un torneo: goleadores, asistentes y tarjetas, en un podio con los tres primeros y una lista con el resto.
/// Quien tiene equipo alterna entre todo el torneo y solo sus compañeros, y en «Todo el torneo» se ve en qué puesto está.
class EventLeadersTab extends StatefulWidget {
  static const int _podiumSize = 3;
  static const int _skeletonRows = 5;
  static const double _skeletonRowHeight = 64;

  final String eventId;

  /// El jugador de la cuenta, para resaltarlo y decirle su puesto; null si aún no tiene.
  final String? myPlayerId;

  /// El equipo activo: lo que abarca «Mi equipo». Null si aún no tiene (no se ofrece ese alcance).
  final String? myTeamId;

  const EventLeadersTab({super.key, required this.eventId, this.myPlayerId, this.myTeamId});

  @override
  State<EventLeadersTab> createState() => _EventLeadersTabState();
}

class _EventLeadersTabState extends State<EventLeadersTab> {
  late Future<List<PlayerStatsModel>> _stats;
  LeaderboardKind _kind = LeaderboardKind.scorers;
  LeaderboardScope _scope = LeaderboardScope.event;

  bool get _hasTeam => widget.myTeamId != null;

  @override
  void initState() {
    super.initState();
    _stats = getIt<PlayerStatsService>().getByEvent(widget.eventId);
  }

  Future<void> _reload() async {
    setState(() => _stats = getIt<PlayerStatsService>().getByEvent(widget.eventId));
    await _stats.catchError((_) => <PlayerStatsModel>[]);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return FutureBuilder<List<PlayerStatsModel>>(
      future: _stats,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return _buildSkeleton();
        if (snapshot.hasError) return ErrorRetry(message: LocaleKeys.rankings_load_error.tr(), onRetry: _reload);
        return _buildLoaded(snapshot.data ?? const []);
      },
    );
  }

  Widget _buildLoaded(List<PlayerStatsModel> stats) {
    final teamIds = widget.myTeamId == null ? const <String>{} : {widget.myTeamId!};
    final leaders = buildLeaderboard(filterStatsByScope(stats, _scope, teamIds), _kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        if (_hasTeam) ...[_buildScopeSelector(), const SizedBox(height: AppSpacing.md)],
        _buildKindChips(),
        const SizedBox(height: AppSpacing.md),
        Expanded(child: _buildList(leaders)),
      ],
    );
  }

  Widget _buildScopeSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: ScopeSegmented<LeaderboardScope>(
        options: [for (final scope in LeaderboardScope.values) ScopeOption(value: scope, label: scope.translationKey.tr())],
        selected: _scope,
        onChanged: (scope) => setState(() => _scope = scope),
      ),
    );
  }

  Widget _buildKindChips() {
    return FilterChips<LeaderboardKind>(
      items: [for (final kind in LeaderboardKind.values) FilterChipItem(value: kind, label: kind.translationKey.tr())],
      selected: _kind,
      onSelected: (kind) => setState(() => _kind = kind),
    );
  }

  Widget _buildList(List<PlayerStatsModel> leaders) {
    if (leaders.isEmpty) return _buildEmpty();
    final podium = leaders.take(EventLeadersTab._podiumSize).toList();
    final rest = leaders.skip(EventLeadersTab._podiumSize).toList();
    final myRank = _scope == LeaderboardScope.event ? findPlayerRank(leaders, widget.myPlayerId) : null;
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.listBottom),
        children: [
          if (myRank != null) ...[MyRankCard(rank: myRank, stats: leaders[myRank - 1], kind: _kind), const SizedBox(height: AppSpacing.lg)],
          LeadersPodium(topPlayers: podium, kind: _kind, highlightPlayerId: widget.myPlayerId),
          if (rest.isNotEmpty) const SizedBox(height: AppSpacing.lg),
          for (var index = 0; index < rest.length; index++) ...[
            LeaderRow(rank: index + EventLeadersTab._podiumSize + 1, player: rest[index], kind: _kind, isMe: rest[index].playerId == widget.myPlayerId),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    final isTeamScope = _scope == LeaderboardScope.myTeam;
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.4,
            child: EmptyState(
              icon: Icons.emoji_events_outlined,
              title: LocaleKeys.rankings_empty_title.tr(),
              subtitle: (isTeamScope ? LocaleKeys.rankings_empty_team_subtitle : LocaleKeys.rankings_empty_subtitle).tr(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        for (var row = 0; row < EventLeadersTab._skeletonRows; row++) ...[
          const SkeletonBox(height: EventLeadersTab._skeletonRowHeight, radius: AppRadius.compact),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
