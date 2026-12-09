import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/competition_data_service.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/event_rankings_service.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_event.dart';
import 'package:sport_platform/modules/admin/competition/data/models/standing_entry.dart';
import 'package:sport_platform/modules/admin/competition/domain/competition_activity.dart';
import 'package:sport_platform/modules/admin/competition/domain/rankings_rules.dart';
import 'package:sport_platform/modules/admin/competition/presentation/providers/competition_store.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_organization_header.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/header_icon_button.dart';
import 'package:sport_platform/shared/widgets/underline_tabs.dart';

/// Read-only standings and player leaders for an administrator-selected event.
class AdminRankingsPage extends StatefulWidget {
  final MenuItemModel item;
  final CompetitionDataService? dataService;
  final EventRankingsService? rankingsService;

  const AdminRankingsPage({
    super.key,
    required this.item,
    this.dataService,
    this.rankingsService,
  });

  @override
  State<AdminRankingsPage> createState() => _AdminRankingsPageState();
}

class _AdminRankingsPageState extends State<AdminRankingsPage> {
  late final _store = CompetitionStore(
    isPlatformOwner: UserSession.current?.isPlatformOwner == true,
    withActivity: false,
    service: widget.dataService,
  );
  late final _rankingsService =
      widget.rankingsService ?? EventRankingsService();
  EventRankings? _rankings;
  String? _eventId;
  String _search = '';
  String? _errorKey;
  bool _isLoading = true;
  int _selectedTab = 0;
  int _page = 0;
  int _rankingsRequest = 0;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _loadEvents() async {
    await _store.load();
    if (!mounted) return;
    if (_store.errorKey != null) {
      setState(() {
        _isLoading = false;
        _errorKey = _store.errorKey;
      });
      return;
    }
    final events = _store.data.events;
    if (events.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorKey = null;
        _eventId = null;
      });
      return;
    }
    final selectedId = _eventId ?? events.first.id;
    await _loadEvent(selectedId);
  }

  Future<void> _loadEvent(String eventId) async {
    final request = ++_rankingsRequest;
    setState(() {
      _eventId = eventId;
      _rankings = null;
      _errorKey = null;
      _isLoading = true;
      _page = 0;
    });
    try {
      final rankings = await _rankingsService.load(eventId);
      if (!mounted || request != _rankingsRequest) return;
      setState(() {
        _rankings = rankings;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      AppLogger.error('AdminRankingsPage._loadEvent', error, stackTrace);
      if (!mounted || request != _rankingsRequest) return;
      setState(() {
        _errorKey = LocaleKeys.admin_competition_rankings_load_error;
        _isLoading = false;
      });
    }
  }

  Future<void> _retry() async {
    if (_store.errorKey != null || _store.data.events.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorKey = null;
      });
      await _loadEvents();
    } else if (_eventId != null) {
      await _loadEvent(_eventId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      headerAction: HeaderIconButton(
        icon: Icons.refresh,
        semanticLabel: LocaleKeys.admin_competition_refresh.tr(),
        onTap: _retry,
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (_, _) => _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final events = [..._store.data.events]..sort(compareEventsByRelevance);
    if (_store.isLoading && events.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_store.errorKey != null && events.isEmpty) {
      return AdminAsyncBody(
        isLoading: false,
        errorMessage: _store.errorKey!.tr(),
        onRetry: _retry,
        isEmpty: false,
        emptyState: const SizedBox.shrink(),
        child: const SizedBox.shrink(),
      );
    }
    if (events.isEmpty) {
      return AdminAsyncBody.empty(
        icon: Icons.leaderboard_outlined,
        title: LocaleKeys.admin_competition_rankings_empty_title.tr(),
        subtitle:
            (UserSession.current?.isPlatformOwner == true
                    ? LocaleKeys.admin_competition_rankings_empty_hint_owner
                    : LocaleKeys.admin_competition_rankings_empty_hint)
                .tr(),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (UserSession.current?.isPlatformOwner == true
                        ? LocaleKeys.admin_competition_scope_owner
                        : LocaleKeys.admin_competition_scope_administrator)
                    .tr(),
                style: AppTextStyles.caption.copyWith(
                  color: context.palette.ink3,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _eventPicker(events),
            ],
          ),
        ),
        UnderlineTabs(
          labels: [
            LocaleKeys.admin_competition_rankings_tab_standings.tr(),
            for (final metric in LeaderMetric.values) metric.label.tr(),
          ],
          selectedIndex: _selectedTab,
          onChanged: (index) => setState(() {
            _selectedTab = index;
            _page = 0;
          }),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: AppSearchField(
            hint: LocaleKeys.admin_common_search.tr(),
            onChanged: (value) => setState(() {
              _search = value;
              _page = 0;
            }),
          ),
        ),
        Expanded(child: _buildRows()),
        _buildPagination(),
      ],
    );
  }

  Widget _eventPicker(List<CompetitionEvent> events) {
    return DropdownButtonFormField<String>(
      initialValue: events.any((event) => event.id == _eventId)
          ? _eventId
          : events.first.id,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: LocaleKeys.admin_competition_rankings_event_picker_title
            .tr(),
        prefixIcon: const Icon(Icons.emoji_events_outlined),
      ),
      items: [
        for (final event in events)
          DropdownMenuItem(
            value: event.id,
            child: Text(_eventLabel(event), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (value) {
        if (value != null && value != _eventId) _loadEvent(value);
      },
    );
  }

  String _eventLabel(CompetitionEvent event) {
    final name = event.name?.trim().isNotEmpty == true
        ? event.name!
        : LocaleKeys.admin_competition_unnamed_event.tr();
    if (!_store.isPlatformOwner) return name;
    final organization = _store.data.organizationNames[event.organizationId];
    final ownerLabel = organization?.trim().isNotEmpty == true
        ? organization!
        : LocaleKeys.admin_common_unnamed_organization.tr();
    return '$name · ${LocaleKeys.admin_competition_rankings_owned_by.tr(namedArgs: {'name': ownerLabel})}';
  }

  Widget _buildRows() {
    if (_errorKey != null) {
      return AdminAsyncBody(
        isLoading: _isLoading,
        errorMessage: _isLoading ? null : _errorKey!.tr(),
        onRetry: _retry,
        isEmpty: false,
        emptyState: const SizedBox.shrink(),
        child: const SizedBox.shrink(),
      );
    }
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    final rankings = _rankings;
    if (rankings == null) return const SizedBox.shrink();
    if (_selectedTab == 0) return _buildStandings(rankings.standings);
    return _buildLeaders(rankings);
  }

  Widget _buildStandings(List<StandingEntry> standings) {
    final groups = groupStandings(standings)
        .map(
          (group) => StandingsGroup(
            groupNumber: group.groupNumber,
            rows: group.rows
                .where((row) => matchesSearch(_search, [row.teamName]))
                .toList(),
          ),
        )
        .where((group) => group.rows.isNotEmpty)
        .toList();
    final rows = groups.expand((group) => group.rows).toList();
    if (standings.isEmpty) {
      return AdminAsyncBody.empty(
        icon: Icons.table_chart_outlined,
        title: LocaleKeys.admin_competition_rankings_standings_empty_title.tr(),
        subtitle: LocaleKeys.admin_competition_rankings_standings_empty_hint
            .tr(),
      );
    }
    if (rows.isEmpty) {
      return AdminAsyncBody.empty(
        icon: Icons.search_off,
        title: LocaleKeys.admin_common_no_results.tr(),
        subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
      );
    }
    final pageRows = rows.skip(_page * 10).take(10).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.listBottom,
      ),
      children: [
        if (_store.isPlatformOwner && _eventId != null)
          _selectedEventOrganizationHeader(),
        for (final group in groups)
          if (pageRows.any(group.rows.contains)) ...[
            if (group.groupNumber != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  LocaleKeys.admin_competition_rankings_group.tr(
                    namedArgs: {'name': groupLetter(group.groupNumber!)},
                  ),
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: context.palette.ink,
                  ),
                ),
              ),
            for (final row in pageRows.where(group.rows.contains))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _standingCard(row),
              ),
          ],
      ],
    );
  }

  Widget _standingCard(StandingEntry row) {
    final palette = context.palette;
    final details = [
      '${LocaleKeys.leagues_standings_col_played.tr()}: ${row.played}',
      '${LocaleKeys.leagues_standings_col_won.tr()}: ${row.won}',
      '${LocaleKeys.leagues_standings_col_drawn.tr()}: ${row.drawn}',
      '${LocaleKeys.leagues_standings_col_lost.tr()}: ${row.lost}',
      '${LocaleKeys.leagues_standings_col_gd.tr()}: ${row.goalDifference}',
    ];
    return AdminRowCard(
      title: '${row.position}. ${row.teamName}',
      details: details,
      leading: CircleAvatar(
        backgroundColor: palette.actionSoft,
        child: Text(
          '${row.points}',
          style: AppTextStyles.body.copyWith(
            color: palette.actionInk,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      badges: [
        Chip(
          label: Text(LocaleKeys.leagues_standings_col_pts.tr()),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildLeaders(EventRankings rankings) {
    final metric = LeaderMetric.values[_selectedTab - 1];
    final leaders = rankLeaders(rankings.playerStats, metric)
        .where(
          (leader) => matchesSearch(_search, [
            leader.stats.playerName,
            leader.stats.teamName,
          ]),
        )
        .toList();
    if (leaders.isEmpty) {
      final noStats =
          rankings.playerStats.isEmpty ||
          rankLeaders(rankings.playerStats, metric).isEmpty;
      return AdminAsyncBody.empty(
        icon: Icons.person_search_outlined,
        title: noStats
            ? LocaleKeys.admin_competition_rankings_leaders_empty_title.tr()
            : LocaleKeys.admin_common_no_results.tr(),
        subtitle: noStats
            ? LocaleKeys.admin_competition_rankings_leaders_empty_hint.tr()
            : LocaleKeys.admin_common_no_results_hint.tr(),
      );
    }
    final pageRows = leaders.skip(_page * 10).take(10).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.listBottom,
      ),
      children: [
        if (_store.isPlatformOwner && _eventId != null)
          _selectedEventOrganizationHeader(),
        for (final leader in pageRows)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AdminRowCard(
              title:
                  '${leader.position}. ${leader.stats.playerName?.trim().isNotEmpty == true ? leader.stats.playerName : leader.stats.playerId}',
              details: [
                if (leader.stats.teamName?.trim().isNotEmpty == true)
                  leader.stats.teamName!,
              ],
              leading: CircleAvatar(child: Text('${leader.value}')),
            ),
          ),
      ],
    );
  }

  Widget _selectedEventOrganizationHeader() {
    CompetitionEvent? event;
    for (final candidate in _store.data.events) {
      if (candidate.id == _eventId) {
        event = candidate;
        break;
      }
    }
    if (event == null) return const SizedBox.shrink();
    final group = OrganizationGroup<CompetitionEvent>(
      organizationId: event.organizationId,
      organizationName: event.organizationId == null
          ? null
          : _store.data.organizationNames[event.organizationId],
      items: [event],
    );
    return AdminOrganizationHeader(group: group);
  }

  Widget _buildPagination() {
    if (_isLoading || _errorKey != null || _rankings == null) {
      return const SizedBox.shrink();
    }
    int total;
    if (_selectedTab == 0) {
      total = groupStandings(_rankings!.standings)
          .expand((group) => group.rows)
          .where((row) => matchesSearch(_search, [row.teamName]))
          .length;
      if (total == 0) return const SizedBox.shrink();
    } else {
      final metric = LeaderMetric.values[_selectedTab - 1];
      total = rankLeaders(_rankings!.playerStats, metric)
          .where(
            (leader) => matchesSearch(_search, [
              leader.stats.playerName,
              leader.stats.teamName,
            ]),
          )
          .length;
      if (total == 0) return const SizedBox.shrink();
    }
    if (total <= 10) return const SizedBox.shrink();
    final start = _page * 10;
    return AdminPaginationBar(
      firstNumber: start + 1,
      lastNumber: (start + 10).clamp(1, total),
      total: total,
      hasPrevious: _page > 0,
      hasNext: start + 10 < total,
      onPrevious: () => setState(() => _page--),
      onNext: () => setState(() => _page++),
    );
  }
}
