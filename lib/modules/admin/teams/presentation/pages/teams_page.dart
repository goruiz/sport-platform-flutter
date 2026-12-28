import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/modules/menu_item_model.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/status_tone.dart';
import 'package:de_rebote/modules/admin/billing/presentation/widgets/plan_lock_badge.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:de_rebote/modules/admin/teams/domain/team_error_code.dart';
import 'package:de_rebote/modules/admin/teams/domain/team_status.dart';
import 'package:de_rebote/modules/admin/teams/presentation/pages/team_roster_page.dart';
import 'package:de_rebote/modules/admin/teams/presentation/pages/team_stats_page.dart';
import 'package:de_rebote/modules/admin/teams/presentation/pages/team_join_code_page.dart';
import 'package:de_rebote/modules/admin/teams/presentation/providers/teams_notifier.dart';
import 'package:de_rebote/modules/admin/teams/presentation/widgets/team_form_sheet.dart';
import 'package:de_rebote/modules/teams/data/models/team_model.dart';
import 'package:de_rebote/shared/widgets/app_search_field.dart';
import 'package:de_rebote/shared/widgets/app_snackbar.dart';
import 'package:de_rebote/shared/widgets/filter_chips.dart';
import 'package:de_rebote/shared/widgets/status_pill.dart';

class TeamsPage extends StatefulWidget {
  final MenuItemModel item;

  const TeamsPage({super.key, required this.item});

  @override
  State<TeamsPage> createState() => _TeamsPageState();
}

class _TeamsPageState extends State<TeamsPage> {
  final _notifier = TeamsNotifier();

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

  Future<void> _create() => _editForm();

  Future<void> _editForm([TeamModel? team]) async {
    final saved = await TeamFormSheet.show(
      context,
      team: team,
      categories: _notifier.categoryOptions,
      onSave: (request) async {
        if (team == null) {
          await _notifier.create(request);
        } else {
          await _notifier.update(team.id, request);
        }
      },
    );
    if (saved && mounted) {
      AppSnackbar.success(
        context,
        team == null
            ? LocaleKeys.admin_common_created.tr()
            : LocaleKeys.admin_common_saved.tr(),
      );
    }
  }

  Future<void> _delete(TeamModel team) async {
    final confirmed = await confirmDeletion(
      context,
      name: team.name,
      warning: LocaleKeys.admin_teams_delete_warning.tr(),
    );
    if (!confirmed || !mounted) return;
    await runAdminAction(
      context,
      () => _notifier.delete(team.id),
      successMessage: LocaleKeys.admin_common_deleted.tr(),
      errorMessage: (failure) {
        final key = teamErrorKeyOf(failure);
        return key?.tr() ??
            describeFailure(
              failure,
              fallbackKey: LocaleKeys.admin_common_delete_error,
            );
      },
      errorFallbackKey: LocaleKeys.admin_common_delete_error,
    );
  }

  Future<void> _open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      floatingAction: FloatingActionButton(
        onPressed: _create,
        tooltip: LocaleKeys.admin_common_create.tr(),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (_, _) => _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final teams = _notifier.groups.expand((group) => group.items).toList();
    final isFilteredEmpty = teams.isEmpty && _notifier.hasAnyTeam;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: AppSearchField(
            hint: LocaleKeys.admin_teams_search_hint.tr(),
            onChanged: _notifier.search,
          ),
        ),
        if (_notifier.hasAnyTeam) ...[
          _buildStatusFilters(),
          if (_notifier.categoryOptions.isNotEmpty) _buildCategoryFilter(),
        ],
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: teams.isEmpty,
            emptyState: isFilteredEmpty
                ? AdminAsyncBody.empty(
                    icon: Icons.search_off,
                    title: LocaleKeys.admin_common_no_results.tr(),
                    subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
                  )
                : AdminAsyncBody.empty(
                    icon: Icons.groups_outlined,
                    title: LocaleKeys.admin_teams_empty_title.tr(),
                    subtitle: LocaleKeys.admin_teams_empty_subtitle.tr(),
                    onCreate: _create,
                    createLabel: LocaleKeys.admin_common_create.tr(),
                  ),
            child: RefreshIndicator(
              onRefresh: _notifier.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  0,
                  AppSpacing.page,
                  AppSpacing.listBottom * 3,
                ),
                children: [
                  for (final team in teams) ...[
                    _teamCard(team),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusFilters() {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: FilterChips<TeamStatus?>(
        selected: _notifier.statusFilter,
        onSelected: _notifier.filterByStatus,
        items: [
          FilterChipItem(
            value: null,
            label: LocaleKeys.admin_common_all.tr(),
            count: _notifier.countWithStatus(null),
          ),
          for (final status in TeamStatus.values)
            FilterChipItem(
              value: status,
              label: status.translationKey.tr(),
              count: _notifier.countWithStatus(status),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.page,
      0,
      AppSpacing.page,
      AppSpacing.sm,
    ),
    child: DropdownButtonFormField<String?>(
      initialValue: _notifier.categoryFilter,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: LocaleKeys.admin_teams_category_picker.tr(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(LocaleKeys.admin_teams_category_all.tr()),
        ),
        for (final category in _notifier.categoryOptions)
          DropdownMenuItem<String?>(
            value: category.id,
            child: Text(category.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: _notifier.filterByCategory,
    ),
  );

  Widget _teamCard(TeamModel team) {
    final status = TeamStatus.parse(team.status);
    final category = _notifier.categoryNameOf(team);
    final card = AdminRowCard(
      title: team.name,
      details: [
        category ??
            (team.categoryId == null
                ? LocaleKeys.admin_teams_no_category.tr()
                : ''),
      ].where((text) => text.isNotEmpty).toList(),
      badges: [
        StatusPill(
          label: status?.translationKey.tr() ??
              team.status ??
              LocaleKeys.admin_teams_no_status.tr(),
          tone: status?.tone ?? StatusTone.mute,
        ),
        if (team.isLockedByPlan) PlanLockBadge(hint: LocaleKeys.admin_billing_plan_lock_teams_team_badge_hint.tr()),
      ],
      leading: _TeamLogo(url: team.logoUrl),
      onTap: () => _open(TeamRosterPage(team: team)),
      actions: [
        AdminRowAction(
          icon: Icons.people_outline,
          label: LocaleKeys.admin_teams_actions_players.tr(),
          onTap: () => _open(TeamRosterPage(team: team)),
        ),
        AdminRowAction(
          icon: Icons.bar_chart,
          label: LocaleKeys.admin_teams_actions_stats.tr(),
          onTap: () => _open(TeamStatsPage(team: team)),
        ),
        AdminRowAction(
          icon: Icons.key_outlined,
          label: LocaleKeys.admin_teams_actions_join_code.tr(),
          onTap: () => _open(TeamJoinCodePage(team: team)),
        ),
        AdminRowAction(
          icon: Icons.edit_outlined,
          label: LocaleKeys.admin_common_edit.tr(),
          onTap: () => _editForm(team),
        ),
        AdminRowAction(
          icon: Icons.delete_outline,
          label: LocaleKeys.admin_common_delete.tr(),
          onTap: () => _delete(team),
          isDestructive: true,
        ),
      ],
    );
    return PlanLockedFade(isLocked: team.isLockedByPlan, child: card);
  }
}

class _TeamLogo extends StatelessWidget {
  final String? url;

  const _TeamLogo({this.url});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final logo = url;
    return CircleAvatar(
      backgroundColor: palette.actionSoft,
      foregroundColor: palette.actionInk,
      child: logo == null || logo.isEmpty
          ? const Icon(Icons.sports_soccer)
          : ClipOval(
              child: Image.network(
                logo,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(
                  Icons.sports_soccer,
                  color: palette.actionInk,
                ),
              ),
            ),
    );
  }
}
