import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_list_view.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_day_list.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/filter_chips.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

/// Los partidos de un torneo, en bloques por día y con las mismas fichas que la pantalla de Partidos (Próximos · Resultados ·
/// Todos). Abre en lo que hay para ver: los próximos y, si no queda ninguno, los resultados.
class LeagueMatchesTab extends StatefulWidget {
  static const int _skeletonRows = 4;
  static const double _skeletonRowHeight = 84;

  final List<MatchModel> matches;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final String? myTeamId;
  final String Function(MatchModel match) homeNameOf;
  final String Function(MatchModel match) awayNameOf;
  final void Function(MatchModel match) onOpen;

  /// El reloj, solo para decidir qué es próximo y qué ya pasó; por defecto el del sistema.
  final DateTime? now;

  const LeagueMatchesTab({
    super.key,
    required this.matches,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.myTeamId,
    required this.homeNameOf,
    required this.awayNameOf,
    required this.onOpen,
    this.now,
  });

  @override
  State<LeagueMatchesTab> createState() => _LeagueMatchesTabState();
}

class _LeagueMatchesTabState extends State<LeagueMatchesTab> {
  /// Lo que la persona eligió; mientras no elija, se abre en [_defaultFilter].
  MatchListFilter? _chosenFilter;

  MatchListFilter _defaultFilter(Map<MatchListFilter, int> counts) {
    if ((counts[MatchListFilter.upcoming] ?? 0) > 0) return MatchListFilter.upcoming;
    if ((counts[MatchListFilter.results] ?? 0) > 0) return MatchListFilter.results;
    return MatchListFilter.all;
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    if (widget.isLoading) return _buildSkeleton();
    final error = widget.error;
    if (error != null) return ErrorRetry(message: error, onRetry: widget.onRetry);
    if (widget.matches.isEmpty) {
      return EmptyState(
        icon: Icons.sports_score_outlined,
        title: LocaleKeys.leagues_matches_empty.tr(),
        subtitle: LocaleKeys.leagues_matches_empty_subtitle.tr(),
      );
    }
    final now = widget.now ?? DateTime.now();
    final counts = countMatchesByFilter(widget.matches, now);
    final filter = _chosenFilter ?? _defaultFilter(counts);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        FilterChips<MatchListFilter>(
          items: [
            FilterChipItem(value: MatchListFilter.upcoming, label: LocaleKeys.mobile_matches_upcoming.tr(), count: counts[MatchListFilter.upcoming]),
            FilterChipItem(value: MatchListFilter.results, label: LocaleKeys.mobile_matches_results.tr(), count: counts[MatchListFilter.results]),
            FilterChipItem(value: MatchListFilter.all, label: LocaleKeys.mobile_matches_all.tr(), count: counts[MatchListFilter.all]),
          ],
          selected: filter,
          onSelected: (chosen) => setState(() => _chosenFilter = chosen),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: MatchDayList(
            view: buildMatchListView(widget.matches, filter, now),
            homeNameOf: widget.homeNameOf,
            awayNameOf: widget.awayNameOf,
            myTeamId: widget.myTeamId,
            onOpen: widget.onOpen,
            onRefresh: () async => widget.onRetry(),
          ),
        ),
      ],
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        for (var row = 0; row < LeagueMatchesTab._skeletonRows; row++) ...[
          const SkeletonBox(height: LeagueMatchesTab._skeletonRowHeight, radius: AppRadius.row),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
