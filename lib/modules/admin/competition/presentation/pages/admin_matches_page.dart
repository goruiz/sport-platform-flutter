import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/competition_data_service.dart';
import 'package:sport_platform/modules/admin/competition/domain/match_lines.dart';
import 'package:sport_platform/modules/admin/competition/domain/match_progress.dart';
import 'package:sport_platform/modules/admin/competition/presentation/providers/competition_store.dart';
import 'package:sport_platform/modules/admin/competition/presentation/providers/matches_notifier.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_organization_header.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/header_icon_button.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Read-only administrator match browser (`/matches`).
class AdminMatchesPage extends StatefulWidget {
  final MenuItemModel item;
  final CompetitionDataService? dataService;

  const AdminMatchesPage({super.key, required this.item, this.dataService});

  @override
  State<AdminMatchesPage> createState() => _AdminMatchesPageState();
}

class _AdminMatchesPageState extends State<AdminMatchesPage> {
  late final _store = CompetitionStore(
    isPlatformOwner: UserSession.current?.isPlatformOwner == true,
    withActivity: true,
    service: widget.dataService,
  );
  late final _notifier = MatchesNotifier(_store);

  @override
  void initState() {
    super.initState();
    _notifier.useUnknownTeamLabel(
      LocaleKeys.admin_competition_unknown_team.tr(),
    );
    _store.load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _notifier.useUnknownTeamLabel(
      LocaleKeys.admin_competition_unknown_team.tr(),
    );
  }

  @override
  void dispose() {
    _notifier.dispose();
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      headerAction: HeaderIconButton(
        icon: Icons.refresh,
        semanticLabel: LocaleKeys.admin_competition_refresh.tr(),
        onTap: _store.load,
      ),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (_, _) => _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    final groups = _notifier.groups;
    final isEmpty = !_notifier.hasAnyMatch;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: AppSearchField(
            hint: LocaleKeys.admin_competition_matches_search_hint.tr(),
            onChanged: _notifier.setSearch,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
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
              _buildEventFilter(),
            ],
          ),
        ),
        _buildProgressFilters(),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _store.isLoading && _store.data.events.isEmpty,
            errorMessage: _store.errorKey?.tr(),
            onRetry: _store.load,
            isEmpty: isEmpty,
            emptyState: AdminAsyncBody.empty(
              icon: Icons.sports,
              title: LocaleKeys.admin_competition_matches_empty_title.tr(),
              subtitle:
                  (UserSession.current?.isPlatformOwner == true
                          ? LocaleKeys
                                .admin_competition_matches_empty_hint_owner
                          : LocaleKeys.admin_competition_matches_empty_hint)
                      .tr(),
            ),
            child: groups.isEmpty
                ? AdminAsyncBody.empty(
                    icon: Icons.search_off,
                    title: LocaleKeys.admin_common_no_results.tr(),
                    subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
                  )
                : RefreshIndicator(
                    onRefresh: _store.load,
                    child: Opacity(
                      opacity: _store.isLoading ? 0.5 : 1,
                      child: ListView(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.listBottom,
                        ),
                        children: [
                          for (final group in groups) ..._buildGroup(group),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildEventFilter() {
    final options = _notifier.eventOptions;
    return DropdownButtonFormField<String?>(
      initialValue: _notifier.eventId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: LocaleKeys.admin_competition_event_picker_title.tr(),
        prefixIcon: const Icon(Icons.emoji_events_outlined),
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(
            LocaleKeys.admin_competition_all_events.tr(),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        for (final event in options)
          DropdownMenuItem<String?>(
            value: event.id,
            child: Text(
              (event.name?.trim().isNotEmpty == true
                  ? event.name!
                  : LocaleKeys.admin_competition_unnamed_event.tr()),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: _notifier.setEvent,
    );
  }

  Widget _buildProgressFilters() {
    final counts = _notifier.counts;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.page,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          _filterChip(
            LocaleKeys.admin_competition_filter_all.tr(),
            _notifier.totalWithoutProgressFilter,
            _notifier.progress == null,
            () => _notifier.setProgress(null),
          ),
          for (final progress in MatchProgress.values) ...[
            const SizedBox(width: AppSpacing.sm),
            _filterChip(
              progress.label.tr(),
              counts[progress] ?? 0,
              _notifier.progress == progress,
              () => _notifier.setProgress(progress),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filterChip(
    String label,
    int count,
    bool selected,
    VoidCallback onTap,
  ) {
    final palette = context.palette;
    return FilterChip(
      label: Text('$label · $count'),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: palette.actionSoft,
      checkmarkColor: palette.actionInk,
      labelStyle: AppTextStyles.caption.copyWith(
        color: selected ? palette.actionInk : palette.ink2,
      ),
      visualDensity: VisualDensity.compact,
      showCheckmark: false,
    );
  }

  List<Widget> _buildGroup(OrganizationGroup<MatchLine> group) {
    final pageIndex = _notifier.pageIndexOf(group, group.items.length);
    final start = pageIndex * MatchesNotifier.pageSize;
    final page = group.items
        .skip(start)
        .take(MatchesNotifier.pageSize)
        .toList();
    return [
      if (_notifier.store.isPlatformOwner)
        AdminOrganizationHeader(group: group),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.sm,
        ),
        child: Text(
          LocaleKeys.admin_competition_matches_group_summary.tr(
            namedArgs: {'count': '${group.items.length}'},
          ),
          style: AppTextStyles.caption.copyWith(color: context.palette.ink2),
        ),
      ),
      for (final line in page)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: _buildMatch(line),
        ),
      if (group.items.length > MatchesNotifier.pageSize)
        AdminPaginationBar(
          firstNumber: start + 1,
          lastNumber: start + page.length,
          total: group.items.length,
          hasPrevious: pageIndex > 0,
          hasNext: start + page.length < group.items.length,
          onPrevious: () => _notifier.goToPage(group, pageIndex - 1),
          onNext: () => _notifier.goToPage(group, pageIndex + 1),
        ),
    ];
  }

  Widget _buildMatch(MatchLine line) {
    final match = line.match;
    final score = match.hasScore
        ? '${match.homeScore} – ${match.awayScore}'
        : '—';
    final date = DateFormat.yMMMd(
      context.locale.toString(),
    ).add_jm().format(match.matchDate.toLocal());
    final details = <String>[
      if (line.eventName?.trim().isNotEmpty == true) line.eventName!,
      date,
      if (match.location?.trim().isNotEmpty == true) match.location!,
    ];
    return AdminRowCard(
      title: '${line.homeTeamName}  $score  ${line.awayTeamName}',
      details: details,
      leading: Icon(Icons.sports_soccer, color: context.palette.ink3),
      badges: [
        StatusPill(label: line.progress.label.tr(), tone: line.progress.tone),
      ],
    );
  }
}
