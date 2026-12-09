import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/competition_data_service.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/team_and_user_reports_service.dart';
import 'package:sport_platform/modules/admin/competition/data/models/team_report_line.dart';
import 'package:sport_platform/modules/admin/competition/data/models/users_report.dart';
import 'package:sport_platform/modules/admin/competition/domain/report_rows.dart';
import 'package:sport_platform/modules/admin/competition/domain/report_view.dart';
import 'package:sport_platform/modules/admin/competition/domain/users_report_rules.dart';
import 'package:sport_platform/modules/admin/competition/presentation/providers/competition_store.dart';
import 'package:sport_platform/modules/admin/competition/presentation/providers/on_demand_report.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_organization_header.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/header_icon_button.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';
import 'package:sport_platform/shared/widgets/underline_tabs.dart';

/// Read-only activity, team and account reports.
class AdminReportsPage extends StatefulWidget {
  final MenuItemModel item;
  final CompetitionDataService? dataService;
  final TeamAndUserReportsService? reportsService;

  const AdminReportsPage({
    super.key,
    required this.item,
    this.dataService,
    this.reportsService,
  });

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  static const _pageSize = 10;

  late final _store = CompetitionStore(
    isPlatformOwner: UserSession.current?.isPlatformOwner == true,
    withActivity: true,
    service: widget.dataService,
  );
  late final _reportsService =
      widget.reportsService ?? TeamAndUserReportsService();
  late final _teams = OnDemandReport<List<TeamReportLine>>(
    _reportsService.getTeamLines,
  );
  late final _users = OnDemandReport<UsersReport>(
    _reportsService.getUsersReport,
  );
  ReportView _view = ReportView.events;
  String _search = '';
  final TextEditingController _searchController = TextEditingController();
  final Map<String?, int> _eventPageByOrganization = {};
  final Map<String?, int> _teamPageByOrganization = {};

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    _teams.dispose();
    _users.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _selectView(int index) {
    final selected = ReportView.values[index];
    final previous = _view;
    setState(() {
      _view = selected;
      if (selected == ReportView.users || previous == ReportView.users) {
        _search = '';
        _searchController.clear();
      }
      _eventPageByOrganization.clear();
      _teamPageByOrganization.clear();
    });
    if (selected == ReportView.teams) _teams.ensureLoaded();
    if (selected == ReportView.users) _users.ensureLoaded();
  }

  Future<void> _retry() async {
    switch (_view) {
      case ReportView.events:
        await _store.load();
        return;
      case ReportView.teams:
        await _teams.reload();
        return;
      case ReportView.users:
        await _users.reload();
        return;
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
        builder: (_, _) => Column(
          children: [
            UnderlineTabs(
              labels: [for (final view in ReportView.values) view.label.tr()],
              selectedIndex: ReportView.values.indexOf(_view),
              onChanged: _selectView,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                0,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  (UserSession.current?.isPlatformOwner == true
                          ? LocaleKeys.admin_competition_scope_owner
                          : LocaleKeys.admin_competition_scope_administrator)
                      .tr(),
                  style: AppTextStyles.caption.copyWith(
                    color: context.palette.ink3,
                  ),
                ),
              ),
            ),
            if (_view != ReportView.users)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  AppSpacing.sm,
                ),
                child: AppSearchField(
                  controller: _searchController,
                  hint: _view == ReportView.events
                      ? LocaleKeys.admin_common_search.tr()
                      : LocaleKeys.admin_competition_reports_teams_search_hint
                            .tr(),
                  onChanged: (value) => setState(() {
                    _search = value;
                    _eventPageByOrganization.clear();
                    _teamPageByOrganization.clear();
                  }),
                ),
              ),
            Expanded(child: _buildSelectedView()),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedView() {
    switch (_view) {
      case ReportView.events:
        if (_store.isLoading && _store.data.events.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_store.errorKey != null && _store.data.events.isEmpty) {
          return AdminAsyncBody(
            isLoading: false,
            errorMessage: _store.errorKey!.tr(),
            onRetry: _retry,
            isEmpty: false,
            emptyState: const SizedBox.shrink(),
            child: const SizedBox.shrink(),
          );
        }
        return _buildEventReport();
      case ReportView.teams:
        return ListenableBuilder(
          listenable: _teams,
          builder: (_, _) => _buildTeamsReport(),
        );
      case ReportView.users:
        return ListenableBuilder(
          listenable: _users,
          builder: (_, _) => _buildUsersReport(),
        );
    }
  }

  Widget _buildEventReport() {
    final rows = buildEventReportRows(_store.data, _store.activityByEventId);
    final totals = sumReportRows(rows);
    if (rows.isEmpty) {
      return AdminAsyncBody.empty(
        icon: Icons.analytics_outlined,
        title: LocaleKeys.admin_competition_reports_empty_title.tr(),
        subtitle:
            (UserSession.current?.isPlatformOwner == true
                    ? LocaleKeys.admin_competition_reports_empty_hint_owner
                    : LocaleKeys.admin_competition_reports_empty_hint)
                .tr(),
      );
    }
    final visible = rows
        .where((row) => matchesSearch(_search, [row.event.name]))
        .toList();
    final groups = _store.groupItems(
      visible,
      (row) => row.event.organizationId,
    );
    return RefreshIndicator(
      onRefresh: _store.load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom),
        children: [
          _buildEventSummary(
            totals,
            rows
                .map((row) => row.event.organizationId)
                .whereType<String>()
                .toSet()
                .length,
          ),
          if (visible.isEmpty)
            AdminAsyncBody.empty(
              icon: Icons.search_off,
              title: LocaleKeys.admin_common_no_results.tr(),
              subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
            ),
          for (final group in groups) ..._eventGroup(group),
        ],
      ),
    );
  }

  Widget _buildEventSummary(EventReportTotals totals, int organizations) {
    final average = NumberFormat.decimalPattern(
      context.locale.toString(),
    ).format(totals.goalsPerMatch);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.md,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          _metric(
            LocaleKeys.admin_competition_reports_tile_organizations.tr(),
            '${_store.isPlatformOwner ? organizations : 1}',
            LocaleKeys.admin_competition_reports_tile_organizations_hint.tr(),
            Icons.apartment,
          ),
          _metric(
            LocaleKeys.admin_competition_reports_tile_events.tr(),
            '${totals.events}',
            LocaleKeys.admin_competition_reports_tile_events_hint.tr(
              namedArgs: {'count': '${totals.activeEvents}'},
            ),
            Icons.emoji_events_outlined,
          ),
          _metric(
            LocaleKeys.admin_competition_reports_tile_teams.tr(),
            '${totals.teams}',
            LocaleKeys.admin_competition_reports_tile_teams_hint.tr(),
            Icons.groups_outlined,
          ),
          _metric(
            LocaleKeys.admin_competition_reports_tile_matches.tr(),
            '${totals.played}',
            LocaleKeys.admin_competition_reports_tile_matches_hint.tr(),
            Icons.sports,
          ),
          _metric(
            LocaleKeys.admin_competition_reports_tile_awaiting.tr(),
            '${totals.awaitingResult}',
            LocaleKeys.admin_competition_reports_tile_awaiting_hint.tr(),
            Icons.pending_actions,
          ),
          _metric(
            LocaleKeys.admin_competition_reports_tile_goals.tr(),
            '${totals.goals}',
            LocaleKeys.admin_competition_reports_tile_goals_hint.tr(
              namedArgs: {'average': average},
            ),
            Icons.sports_soccer,
          ),
        ],
      ),
    );
  }

  Widget _metric(
    String title,
    String value,
    String hint,
    IconData icon,
  ) => SizedBox(
    width:
        (MediaQuery.sizeOf(context).width -
            AppSpacing.page * 2 -
            AppSpacing.sm) /
        2,
    child: AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: context.palette.actionInk),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: AppTextStyles.cardTitle.copyWith(color: context.palette.ink),
          ),
          Text(
            title,
            style: AppTextStyles.caption.copyWith(color: context.palette.ink2),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            hint,
            style: AppTextStyles.footnote.copyWith(color: context.palette.ink3),
          ),
        ],
      ),
    ),
  );

  List<Widget> _eventGroup(OrganizationGroup<EventReportRow> group) {
    final pageIndex = _pageOf(
      _eventPageByOrganization,
      group,
      group.items.length,
    );
    final start = pageIndex * _pageSize;
    final page = group.items.skip(start).take(_pageSize);
    final subtotal = sumReportRows(group.items);
    return [
      if (_store.isPlatformOwner) AdminOrganizationHeader(group: group),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.sm,
        ),
        child: Text(
          LocaleKeys.admin_competition_reports_group_summary.tr(
            namedArgs: {
              'events': '${subtotal.events}',
              'matches': '${subtotal.matches}',
            },
          ),
          style: AppTextStyles.caption.copyWith(color: context.palette.ink2),
        ),
      ),
      for (final row in page)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: AdminRowCard(
            title: row.event.name?.trim().isNotEmpty == true
                ? row.event.name!
                : LocaleKeys.admin_competition_unnamed_event.tr(),
            details: [
              '${LocaleKeys.admin_competition_reports_event_teams.tr()}: ${row.activity.teams}',
              '${LocaleKeys.admin_competition_reports_event_matches.tr()}: ${row.activity.matches}',
              '${LocaleKeys.admin_competition_reports_event_played.tr()}: ${row.activity.played}',
              '${LocaleKeys.admin_competition_reports_event_awaiting.tr()}: ${row.activity.awaitingResult}',
              '${LocaleKeys.admin_competition_reports_event_goals.tr()}: ${row.activity.goals} · '
                  '${LocaleKeys.admin_competition_reports_event_average.tr()}: '
                  '${NumberFormat.decimalPattern(context.locale.toString()).format(row.goalsPerMatch)}',
            ],
            leading: const Icon(Icons.emoji_events_outlined),
            badges: [
              if (row.event.status != null)
                StatusPill.forEvent(row.event.status!.apiValue),
            ],
          ),
        ),
      if (group.items.length > _pageSize)
        AdminPaginationBar(
          firstNumber: start + 1,
          lastNumber: (start + _pageSize).clamp(1, group.items.length),
          total: group.items.length,
          hasPrevious: pageIndex > 0,
          hasNext: start + _pageSize < group.items.length,
          onPrevious: () => setState(
            () =>
                _eventPageByOrganization[group.organizationId] = pageIndex - 1,
          ),
          onNext: () => setState(
            () =>
                _eventPageByOrganization[group.organizationId] = pageIndex + 1,
          ),
        ),
    ];
  }

  Widget _buildTeamsReport() {
    if (_teams.isLoading && _teams.data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_teams.hasFailed) {
      return AdminAsyncBody(
        isLoading: false,
        errorMessage: LocaleKeys.admin_competition_reports_teams_load_error
            .tr(),
        onRetry: _retry,
        isEmpty: false,
        emptyState: const SizedBox.shrink(),
        child: const SizedBox.shrink(),
      );
    }
    final lines = _teams.data ?? const <TeamReportLine>[];
    final groups = _store.groupItems(
      lines.where((line) => matchesSearch(_search, [line.teamName])).toList(),
      (line) => line.organizationId,
    );
    if (lines.isEmpty) {
      return AdminAsyncBody.empty(
        icon: Icons.groups_outlined,
        title: LocaleKeys.admin_competition_reports_teams_empty_title.tr(),
        subtitle:
            (UserSession.current?.isPlatformOwner == true
                    ? LocaleKeys
                          .admin_competition_reports_teams_empty_hint_owner
                    : LocaleKeys.admin_competition_reports_teams_empty_hint)
                .tr(),
      );
    }
    if (groups.isEmpty) {
      return AdminAsyncBody.empty(
        icon: Icons.search_off,
        title: LocaleKeys.admin_common_no_results.tr(),
        subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
      );
    }
    return RefreshIndicator(
      onRefresh: _teams.reload,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom),
        children: [for (final group in groups) ..._teamGroup(group)],
      ),
    );
  }

  List<Widget> _teamGroup(OrganizationGroup<TeamReportLine> group) {
    final pageIndex = _pageOf(
      _teamPageByOrganization,
      group,
      group.items.length,
    );
    final start = pageIndex * _pageSize;
    final page = group.items.skip(start).take(_pageSize);
    return [
      if (_store.isPlatformOwner) AdminOrganizationHeader(group: group),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.sm,
        ),
        child: Text(
          LocaleKeys.admin_competition_reports_teams_group_summary.tr(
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
          child: AdminRowCard(
            title: line.teamName,
            details: [
              '${LocaleKeys.admin_competition_reports_col_events.tr()}: ${line.eventsEnrolled}',
              '${LocaleKeys.admin_competition_reports_col_played.tr()}: ${line.matchesPlayed}',
              '${LocaleKeys.admin_competition_reports_col_wins.tr()}: ${line.wins}',
              '${LocaleKeys.admin_competition_reports_col_draws.tr()}: ${line.draws}',
              '${LocaleKeys.admin_competition_reports_col_losses.tr()}: ${line.losses}',
              '${LocaleKeys.admin_competition_reports_col_goals_for.tr()}: ${line.goalsFor}',
              '${LocaleKeys.admin_competition_reports_col_goals_against.tr()}: ${line.goalsAgainst}',
              '${LocaleKeys.admin_competition_reports_col_goal_difference.tr()}: ${line.goalDifference}',
              '${LocaleKeys.admin_competition_reports_col_yellow_cards.tr()}: ${line.yellowCards}',
              '${LocaleKeys.admin_competition_reports_col_red_cards.tr()}: ${line.redCards}',
              '${LocaleKeys.admin_competition_reports_col_fouls.tr()}: ${line.fouls}',
            ],
            leading: const Icon(Icons.groups_outlined),
          ),
        ),
      if (group.items.length > _pageSize)
        AdminPaginationBar(
          firstNumber: start + 1,
          lastNumber: (start + _pageSize).clamp(1, group.items.length),
          total: group.items.length,
          hasPrevious: pageIndex > 0,
          hasNext: start + _pageSize < group.items.length,
          onPrevious: () => setState(
            () => _teamPageByOrganization[group.organizationId] = pageIndex - 1,
          ),
          onNext: () => setState(
            () => _teamPageByOrganization[group.organizationId] = pageIndex + 1,
          ),
        ),
    ];
  }

  Widget _buildUsersReport() {
    if (_users.isLoading && _users.data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_users.hasFailed) {
      return AdminAsyncBody(
        isLoading: false,
        errorMessage: LocaleKeys.admin_competition_reports_users_load_error
            .tr(),
        onRetry: _retry,
        isEmpty: false,
        emptyState: const SizedBox.shrink(),
        child: const SizedBox.shrink(),
      );
    }
    final report = _users.data;
    if (report == null) return const SizedBox.shrink();
    final totalAccounts = report.owners + report.admins + report.appUsers;
    final accountsHint = _store.isPlatformOwner
        ? LocaleKeys.admin_competition_reports_users_accounts_hint_owner
        : LocaleKeys.admin_competition_reports_users_accounts_hint;
    return RefreshIndicator(
      onRefresh: _users.reload,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.listBottom,
        ),
        children: [
          _userMetric(
            title: LocaleKeys.admin_competition_reports_users_accounts.tr(),
            value: LocaleKeys
                .admin_competition_reports_users_count_with_suspended
                .tr(
                  namedArgs: {
                    'count': '$totalAccounts',
                    'suspended': '${report.suspendedAccounts}',
                  },
                ),
            hint: accountsHint.tr(
              namedArgs: {
                if (_store.isPlatformOwner) 'owners': '${report.owners}',
                'admins': '${report.admins}',
                'appUsers': '${report.appUsers}',
              },
            ),
            icon: Icons.people_outline,
          ),
          _userMetric(
            title: LocaleKeys.admin_competition_reports_users_verified.tr(),
            value: '${report.verifiedEmails}',
            hint: LocaleKeys.admin_competition_reports_users_verified_hint.tr(
              namedArgs: {
                'verified': '${report.verifiedEmails}',
                'unverified': '${report.unverifiedEmails}',
              },
            ),
            icon: Icons.verified_user_outlined,
          ),
          _userMetric(
            title: LocaleKeys.admin_competition_reports_users_with_team.tr(),
            value: '${report.playersWithTeam}',
            hint: LocaleKeys.admin_competition_reports_users_with_team_hint
                .tr(),
            icon: Icons.groups_outlined,
          ),
          if (report.playersWithoutTeam != null)
            _userMetric(
              title: LocaleKeys.admin_competition_reports_users_without_team
                  .tr(),
              value: '${report.playersWithoutTeam}',
              hint: LocaleKeys.admin_competition_reports_users_without_team_hint
                  .tr(),
              icon: Icons.person_off_outlined,
            ),
          _userMetric(
            title: LocaleKeys.admin_competition_reports_users_suspended.tr(),
            value: '${report.suspendedAccounts}',
            hint: LocaleKeys.admin_competition_reports_users_suspended_hint
                .tr(),
            icon: Icons.block_outlined,
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildMonthlyChart(report),
          if (_store.isPlatformOwner) ...[
            const SizedBox(height: AppSpacing.lg),
            _buildOrganizationAccounts(report),
          ],
        ],
      ),
    );
  }

  Widget _userMetric({
    required String title,
    required String value,
    required String hint,
    required IconData icon,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, color: context.palette.actionInk),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.caption.copyWith(
                    color: context.palette.ink2,
                  ),
                ),
                Text(
                  value,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: context.palette.ink,
                  ),
                ),
                Text(
                  hint,
                  style: AppTextStyles.footnote.copyWith(
                    color: context.palette.ink3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildMonthlyChart(UsersReport report) {
    final bars = buildMonthBars(report.accountsByMonth);
    final total = sumMonthlyAccounts(report.accountsByMonth);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocaleKeys.admin_competition_reports_users_chart_title.tr(),
            style: AppTextStyles.sectionTitle.copyWith(
              color: context.palette.ink,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            LocaleKeys.admin_competition_reports_users_chart_summary.tr(
              namedArgs: {'count': '$total'},
            ),
            style: AppTextStyles.caption.copyWith(color: context.palette.ink3),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (bars.isEmpty)
            AdminAsyncBody.empty(
              icon: Icons.bar_chart,
              title: LocaleKeys.admin_common_no_results.tr(),
              subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
            )
          else
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final bar in bars)
                    Expanded(
                      child: Tooltip(
                        message: LocaleKeys
                            .admin_competition_reports_users_chart_bar
                            .tr(
                              namedArgs: {
                                'month': _monthLabel(bar.month),
                                'count': '${bar.month.accounts}',
                              },
                            ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${bar.month.accounts}',
                                style: AppTextStyles.footnote.copyWith(
                                  color: context.palette.ink2,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Container(
                                height: 96 * bar.fraction,
                                decoration: BoxDecoration(
                                  color: context.palette.action,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(AppRadius.sm),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                _monthLabel(bar.month),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.footnote.copyWith(
                                  color: context.palette.ink3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _monthLabel(AccountsByMonth month) {
    final date = month.firstDay;
    return date == null
        ? month.month
        : DateFormat.MMM(context.locale.toString()).format(date);
  }

  Widget _buildOrganizationAccounts(UsersReport report) {
    final organizations = sortOrganizationsByAccounts(
      report.accountsByOrganization,
    );
    if (organizations.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(
          LocaleKeys.admin_competition_reports_users_organizations_empty.tr(),
          style: AppTextStyles.body,
        ),
      );
    }
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocaleKeys.admin_competition_reports_users_organizations_title.tr(),
            style: AppTextStyles.sectionTitle.copyWith(
              color: context.palette.ink,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            LocaleKeys.admin_competition_reports_users_organizations_summary
                .tr(),
            style: AppTextStyles.caption.copyWith(color: context.palette.ink3),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final organization in organizations)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      organization.organizationName?.trim().isNotEmpty == true
                          ? organization.organizationName!
                          : organization.organizationId == null
                          ? LocaleKeys.admin_common_of_platform_owner.tr()
                          : LocaleKeys.admin_common_unnamed_organization.tr(),
                      style: AppTextStyles.body,
                    ),
                  ),
                  Text(
                    '${organization.accounts}',
                    style: AppTextStyles.body.copyWith(
                      color: context.palette.ink2,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  int _pageOf(
    Map<String?, int> pages,
    OrganizationGroup<dynamic> group,
    int total,
  ) {
    final last = total <= 0 ? 0 : (total - 1) ~/ _pageSize;
    final index = pages[group.organizationId] ?? 0;
    return index.clamp(0, last);
  }
}
