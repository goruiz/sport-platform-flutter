import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_list_view.dart';
import 'package:sport_platform/modules/matches/presentation/pages/match_detail_page.dart';
import 'package:sport_platform/modules/matches/presentation/providers/matches_notifier.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_day_list.dart';
import 'package:sport_platform/modules/teams/presentation/widgets/active_team_pill.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/filter_chips.dart';
import 'package:sport_platform/shared/widgets/option_picker_chip.dart';
import 'package:sport_platform/shared/widgets/scope_segmented.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

/// Los partidos del equipo del usuario (por defecto) o de un torneo a elegir, en una sola lista agrupada por día. Las fichas
/// Próximos / Resultados / Todos filtran con su cuenta, y un partido en vivo sube arriba. Un partido se abre para ver su
/// cronología.
class MatchesPage extends StatefulWidget {
  final MenuItemModel item;

  const MatchesPage({super.key, required this.item});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  static const int _skeletonRows = 4;
  static const double _skeletonRowHeight = 84;

  late final MatchesNotifier _notifier;
  MatchListFilter _filter = MatchListFilter.upcoming;

  @override
  void initState() {
    super.initState();
    _notifier = MatchesNotifier(
      matchesService: getIt(),
      eventsSearchService: getIt(),
      courtsService: getIt(),
      playersService: getIt(),
      activeTeam: getIt(),
    )..load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  void _openMatch(MatchModel match) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MatchDetailPage(
          match: match,
          homeName: _notifier.homeName(match),
          awayName: _notifier.awayName(match),
          eventName: _notifier.eventNameOf(match),
          courtName: _notifier.courtName(match.courtId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // «Mi equipo» es el equipo activo: con varios equipos se dice cuál es y se puede cambiar desde aquí.
            ScreenHeader(title: widget.item.localizedName, trailing: _notifier.scope == MatchesScope.mine ? const ActiveTeamPill() : null),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_notifier.loading) return _buildSkeleton();
    final error = _notifier.error;
    if (error != null && _notifier.visibleMatches.isEmpty) return ErrorRetry(message: error.tr(), onRetry: _notifier.load);
    final now = DateTime.now();
    final matches = _notifier.visibleMatches;
    final counts = countMatchesByFilter(matches, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: ScopeSegmented<MatchesScope>(
            options: [
              ScopeOption(value: MatchesScope.mine, label: LocaleKeys.mobile_matches_scope_mine.tr()),
              ScopeOption(value: MatchesScope.all, label: LocaleKeys.mobile_matches_scope_all.tr()),
            ],
            selected: _notifier.scope,
            onChanged: _notifier.selectScope,
          ),
        ),
        // En «Todos» los partidos se ven de un torneo a la vez: este es el que se elige.
        if (_notifier.scope == MatchesScope.all)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: OptionPickerChip(
              options: [for (final event in _notifier.eventOptions) PickerOption(id: event.id, label: event.name)],
              selectedId: _notifier.selectedEventId,
              sheetTitle: LocaleKeys.mobile_matches_pick_event.tr(),
              onSelected: _notifier.selectEvent,
            ),
          ),
        FilterChips<MatchListFilter>(
          items: [
            FilterChipItem(value: MatchListFilter.upcoming, label: LocaleKeys.mobile_matches_upcoming.tr(), count: counts[MatchListFilter.upcoming]),
            FilterChipItem(value: MatchListFilter.results, label: LocaleKeys.mobile_matches_results.tr(), count: counts[MatchListFilter.results]),
            FilterChipItem(value: MatchListFilter.all, label: LocaleKeys.mobile_matches_all.tr(), count: counts[MatchListFilter.all]),
          ],
          selected: _filter,
          onSelected: (filter) => setState(() => _filter = filter),
        ),
        Expanded(child: _notifier.loadingAll ? _buildSkeleton() : _buildList(buildMatchListView(matches, _filter, now))),
      ],
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        for (var row = 0; row < _skeletonRows; row++) ...[
          const SkeletonBox(height: _skeletonRowHeight, radius: AppRadius.row),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildList(MatchListView view) {
    if (view.isEmpty) {
      return RefreshIndicator(
        onRefresh: _notifier.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.45,
              child: EmptyState(
                icon: Icons.sports_soccer_outlined,
                title: LocaleKeys.mobile_matches_empty_title.tr(),
                subtitle: _notifier.scope == MatchesScope.mine
                    ? LocaleKeys.mobile_matches_empty_mine_subtitle.tr()
                    : LocaleKeys.mobile_matches_empty_subtitle.tr(),
              ),
            ),
          ],
        ),
      );
    }
    return MatchDayList(
      view: view,
      homeNameOf: _notifier.homeName,
      awayNameOf: _notifier.awayName,
      myTeamId: _notifier.myTeamId,
      onOpen: _openMatch,
      onRefresh: _notifier.load,
    );
  }
}
