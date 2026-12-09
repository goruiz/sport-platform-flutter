import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/events/domain/event_match_group.dart';
import 'package:sport_platform/modules/admin/events/domain/event_match_row.dart';
import 'package:sport_platform/modules/admin/events/domain/match_form_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/match_result_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/match_row_action.dart';
import 'package:sport_platform/modules/admin/events/presentation/providers/event_matches_notifier.dart';
import 'package:sport_platform/modules/admin/events/presentation/providers/match_events_notifier.dart';
import 'package:sport_platform/modules/admin/events/presentation/utils/match_failure_text.dart';
import 'package:sport_platform/modules/admin/events/presentation/utils/match_stage_label.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_event_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/enums/match_event_type.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/shared/widgets/confirmation_dialog.dart';
import 'package:sport_platform/shared/enums/match_status.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

class EventMatchesPanel extends StatefulWidget {
  final EventModel event;
  final EventMatchGroup? initialGroup;
  final VoidCallback? onChanged;
  final VoidCallback? onOpenChampionship;

  const EventMatchesPanel({
    super.key,
    required this.event,
    this.initialGroup,
    this.onChanged,
    this.onOpenChampionship,
  });

  @override
  State<EventMatchesPanel> createState() => _EventMatchesPanelState();
}

class _EventMatchesPanelState extends State<EventMatchesPanel> {
  late final EventMatchesNotifier _notifier = EventMatchesNotifier(
    event: widget.event,
    initialGroup: widget.initialGroup,
  )..load();

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(EventMatchesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialGroup != oldWidget.initialGroup &&
        widget.initialGroup != null) {
      _notifier.selectGroup(widget.initialGroup!);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ListenableBuilder(
      listenable: _notifier,
      builder: (context, _) {
        if (_notifier.errorKey != null) {
          return ErrorRetry(
            message: _notifier.errorKey!.tr(),
            onRetry: _notifier.load,
          );
        }
        if (_notifier.isLoading) return _skeleton();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.md,
                AppSpacing.page,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppSearchField(
                      hint: LocaleKeys.admin_events_search_hint.tr(),
                      onChanged: _notifier.search,
                    ),
                  ),
                  if (!_notifier.isChampionshipManaged) ...[
                    const SizedBox(width: AppSpacing.sm),
                    IconButton.filled(
                      tooltip: LocaleKeys.admin_common_create.tr(),
                      onPressed: _notifier.canScheduleMatch ? _create : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ],
              ),
            ),
            if (!_notifier.canScheduleMatch)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                child: Text(
                  LocaleKeys.admin_events_teams_need_more.tr(
                    namedArgs: {
                      'min': '2',
                      'missing': '${2 - _notifier.registeredTeams.length}',
                    },
                  ),
                ),
              ),
            SizedBox(
              height: 46,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                scrollDirection: Axis.horizontal,
                children: [
                  for (final group in EventMatchGroup.values)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(
                          '${group.labelKey.tr()} · ${_notifier.groupCounts(LocaleKeys.admin_events_unnamed.tr())[group] ?? 0}',
                        ),
                        selected:
                            _notifier.activeGroup(
                              LocaleKeys.admin_events_unnamed.tr(),
                            ) ==
                            group,
                        onSelected: (_) => _notifier.selectGroup(group),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: _buildRows()),
            if (_filteredRows.length > EventMatchesNotifier.pageSize)
              _pagination(),
          ],
        );
      },
    );
  }

  List<EventMatchRow> get _filteredRows =>
      _notifier.visibleRows(LocaleKeys.admin_events_unnamed.tr());

  Widget _buildRows() {
    final rows = _notifier.pageRows(LocaleKeys.admin_events_unnamed.tr());
    if (rows.isEmpty) {
      return Center(child: Text(LocaleKeys.admin_common_no_results.tr()));
    }
    return RefreshIndicator(
      onRefresh: _notifier.reloadMatches,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.sm,
          AppSpacing.page,
          AppSpacing.listBottom,
        ),
        itemCount: rows.length,
        itemBuilder: (_, index) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: _matchCard(rows[index]),
        ),
      ),
    );
  }

  Widget _matchCard(EventMatchRow row) {
    final match = row.match;
    final palette = context.palette;
    final stageLabel = describeMatchStage(match);
    final statusLabel =
        _matchStatusKey(match.status)?.tr() ??
        LocaleKeys.admin_events_no_status.tr();
    final date = MaterialLocalizations.of(
      context,
    ).formatFullDate(match.matchDate.toLocal());
    final time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(match.matchDate.toLocal()));
    final score = match.hasScore
        ? '${match.homeScore} – ${match.awayScore}'
        : null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${row.homeTeamName}  ${score ?? '–'}  ${row.awayTeamName}',
                  style: AppTextStyles.cardTitle.copyWith(color: palette.ink),
                ),
              ),
              PopupMenuButton<MatchRowAction>(
                tooltip: LocaleKeys.admin_common_actions.tr(),
                onSelected: (action) => _runRowAction(action, row),
                itemBuilder: (_) => [
                  for (final action in row.actions)
                    PopupMenuItem(
                      value: action,
                      child: Text(action.labelKey.tr()),
                    ),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                '$date · $time',
                style: AppTextStyles.caption.copyWith(color: palette.ink2),
              ),
              Text(
                statusLabel,
                style: AppTextStyles.caption.copyWith(
                  color: palette.actionInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (row.venue.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              row.venue,
              style: AppTextStyles.caption.copyWith(color: palette.ink2),
            ),
          ],
          if (row.holidayName != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              row.holidayName!,
              style: AppTextStyles.caption.copyWith(color: palette.warnInk),
            ),
          ],
          if (stageLabel != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              stageLabel.key.tr(namedArgs: stageLabel.args),
              style: AppTextStyles.caption.copyWith(color: palette.ink3),
            ),
          ],
          if (row.canRecordResult)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () =>
                    _recordResult(match, row.homeTeamName, row.awayTeamName),
                icon: const Icon(Icons.scoreboard_outlined),
                label: Text(LocaleKeys.admin_events_report_col_score.tr()),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _runRowAction(MatchRowAction action, EventMatchRow row) async {
    switch (action) {
      case MatchRowAction.edit:
        await _edit(row);
      case MatchRowAction.changeStatus:
        await _changeStatus(row.match);
      case MatchRowAction.events:
        await _openEvents(row.match);
      case MatchRowAction.postpone:
        await _runRequest(() => _notifier.postpone(row.match));
      case MatchRowAction.suspend:
        await _runRequest(() => _notifier.suspend(row.match));
      case MatchRowAction.reschedule:
        await _reschedule(row.match);
      case MatchRowAction.delete:
        await _delete(row.match, row.homeTeamName, row.awayTeamName);
    }
  }

  Future<void> _runRequest(Future<MatchModel> Function() action) async {
    final succeeded = await runAdminAction(
      context,
      () async {
        await action();
      },
      successMessage: LocaleKeys.admin_common_saved.tr(),
      errorMessage: (failure) => describeMatchFailure(
        failure,
        fallbackKey: LocaleKeys.admin_common_save_error,
      ),
      errorFallbackKey: LocaleKeys.admin_common_save_error,
    );
    if (succeeded) widget.onChanged?.call();
  }

  Future<void> _create() async {
    final teamOptions = _notifier.teamOptions(
      LocaleKeys.admin_events_unnamed.tr(),
    );
    final values = await _showMatchForm(teams: teamOptions);
    if (values == null || !mounted) return;
    final succeeded = await runAdminAction(
      context,
      () async {
        await _notifier.create(
          buildCreateMatchRequest(widget.event.id, values),
        );
      },
      successMessage: LocaleKeys.admin_common_created.tr(),
      errorMessage: (failure) => describeMatchFailure(
        failure,
        fallbackKey: LocaleKeys.admin_common_save_error,
      ),
      errorFallbackKey: LocaleKeys.admin_common_save_error,
    );
    if (succeeded) widget.onChanged?.call();
  }

  Future<void> _edit(EventMatchRow row) async {
    final teamOptions = _notifier.teamOptions(
      LocaleKeys.admin_events_unnamed.tr(),
      matchToEdit: row.match,
    );
    final values = await _showMatchForm(teams: teamOptions, match: row.match);
    if (values == null || !mounted) return;
    final succeeded = await runAdminAction(
      context,
      () async {
        await _notifier.update(
          row.match.id,
          buildUpdateMatchRequest(
            values,
            row.match,
            isDataLocked: row.hasStarted,
          ),
        );
      },
      successMessage: LocaleKeys.admin_common_saved.tr(),
      errorMessage: (failure) => describeMatchFailure(
        failure,
        fallbackKey: LocaleKeys.admin_common_save_error,
      ),
      errorFallbackKey: LocaleKeys.admin_common_save_error,
    );
    if (succeeded) widget.onChanged?.call();
  }

  Future<MatchFormValues?> _showMatchForm({
    required List<MatchTeamOption> teams,
    MatchModel? match,
  }) async {
    return showAdminFormSheet<MatchFormValues>(
      context,
      builder: (_) => _MatchFormSheet(
        teams: teams,
        match: match,
        onSubmit: (values) => Navigator.of(context).pop(values),
      ),
    );
  }

  Future<void> _recordResult(MatchModel match, String home, String away) async {
    final draft =
        await showAdminFormSheet<
          ({
            String home,
            String away,
            String homePenalties,
            String awayPenalties,
          })
        >(
          context,
          builder: (_) => _ResultFormSheet(
            homeName: home,
            awayName: away,
            penaltiesEnabled: _notifier.penaltiesEnabled,
            match: match,
            onSubmit: (value) => Navigator.of(context).pop(value),
          ),
        );
    if (draft == null || !mounted) return;
    final parsed = readResultDraft(
      homeText: draft.home,
      awayText: draft.away,
      homePenaltyText: draft.homePenalties,
      awayPenaltyText: draft.awayPenalties,
      penaltiesEnabled: _notifier.penaltiesEnabled,
    );
    if (parsed.draft == null) {
      AppSnackbar.error(
        context,
        parsed.status == ResultDraftStatus.penaltiesIncomplete
            ? LocaleKeys.admin_event_matches_errors_penalties_incomplete.tr()
            : LocaleKeys.admin_common_required_field.tr(),
      );
      return;
    }
    _notifier.setDraft(match.id, parsed.draft);
    final outcome = await _notifier.saveResults(
      LocaleKeys.admin_events_unnamed.tr(),
    );
    if (!mounted) return;
    if (outcome.failed == 0) {
      AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
      widget.onChanged?.call();
    } else {
      final failure = _notifier.resultFailureOf(match.id);
      AppSnackbar.error(
        context,
        failure == null
            ? LocaleKeys.admin_common_save_error.tr()
            : describeMatchFailure(
                failure,
                fallbackKey: LocaleKeys.admin_common_save_error,
              ),
      );
    }
  }

  Future<void> _changeStatus(MatchModel match) async {
    final status = await showModalBottomSheet<MatchStatus>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final option in MatchStatus.values.where(
              (status) => status != MatchStatus.unknown,
            ))
              ListTile(
                title: Text(
                  _matchStatusKey(option)?.tr() ??
                      LocaleKeys.admin_events_no_status.tr(),
                ),
                onTap: () => Navigator.of(sheetContext).pop(option),
              ),
          ],
        ),
      ),
    );
    if (status == null || !mounted) return;
    await _runRequest(
      () => _notifier.update(match.id, {'status': status.apiValue}),
    );
  }

  Future<void> _reschedule(MatchModel match) async {
    final date = await showDatePicker(
      context: context,
      initialDate: match.matchDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    await _runRequest(() => _notifier.reschedule(match, date));
  }

  Future<void> _delete(MatchModel match, String home, String away) async {
    final confirmed = await confirmDeletion(context, name: '$home – $away');
    if (!confirmed || !mounted) return;
    final succeeded = await runAdminAction(
      context,
      () => _notifier.delete(match),
      successMessage: LocaleKeys.admin_common_deleted.tr(),
      errorMessage: (failure) => describeMatchFailure(
        failure,
        fallbackKey: LocaleKeys.admin_common_delete_error,
      ),
      errorFallbackKey: LocaleKeys.admin_common_delete_error,
    );
    if (succeeded) widget.onChanged?.call();
  }

  Future<void> _openEvents(MatchModel match) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _MatchEventsSheet(match: match),
    );
    if (mounted) widget.onChanged?.call();
  }

  Widget _pagination() {
    final visible = _filteredRows.length;
    final page = _notifier.effectivePageIndex(
      LocaleKeys.admin_events_unnamed.tr(),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${page * EventMatchesNotifier.pageSize + 1}–${(page + 1) * EventMatchesNotifier.pageSize > visible ? visible : (page + 1) * EventMatchesNotifier.pageSize} / $visible',
          ),
          IconButton(
            tooltip: LocaleKeys.admin_common_next_page.tr(),
            onPressed: (page + 1) * EventMatchesNotifier.pageSize >= visible
                ? null
                : () => _notifier.goToPage(page + 1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _skeleton() => ListView(
    padding: const EdgeInsets.all(AppSpacing.page),
    children: [
      for (var index = 0; index < 4; index++) ...[
        const SkeletonBox(height: 110),
        const SizedBox(height: AppSpacing.sm),
      ],
    ],
  );

  String? _matchStatusKey(MatchStatus status) => switch (status) {
    MatchStatus.scheduled =>
      LocaleKeys.admin_teams_stats_matches_status_scheduled,
    MatchStatus.inProgress =>
      LocaleKeys.admin_teams_stats_matches_status_in_progress,
    MatchStatus.finished =>
      LocaleKeys.admin_teams_stats_matches_status_finished,
    MatchStatus.completed =>
      LocaleKeys.admin_teams_stats_matches_status_completed,
    MatchStatus.cancelled =>
      LocaleKeys.admin_teams_stats_matches_status_cancelled,
    MatchStatus.postponed =>
      LocaleKeys.admin_teams_stats_matches_status_postponed,
    MatchStatus.suspended =>
      LocaleKeys.admin_teams_stats_matches_status_suspended,
    MatchStatus.rescheduled =>
      LocaleKeys.admin_teams_stats_matches_status_rescheduled,
    MatchStatus.unknown => null,
  };
}

class _MatchFormSheet extends StatefulWidget {
  final List<MatchTeamOption> teams;
  final MatchModel? match;
  final ValueChanged<MatchFormValues> onSubmit;

  const _MatchFormSheet({
    required this.teams,
    required this.onSubmit,
    this.match,
  });

  @override
  State<_MatchFormSheet> createState() => _MatchFormSheetState();
}

class _MatchFormSheetState extends State<_MatchFormSheet> {
  late String? _homeId =
      widget.match?.homeTeamId ?? widget.teams.firstOrNull?.id;
  late String? _awayId =
      widget.match?.awayTeamId ??
      widget.teams.where((team) => team.id != _homeId).firstOrNull?.id;
  late DateTime _date =
      widget.match?.matchDate ?? DateTime.now().add(const Duration(days: 1));

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      setState(
        () => _date = DateTime(
          date.year,
          date.month,
          date.day,
          _date.hour,
          _date.minute,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.match;
    return AdminFormSheetFrame(
      title: current == null
          ? LocaleKeys.admin_common_create.tr()
          : LocaleKeys.admin_event_matches_actions_edit.tr(),
      isSaving: false,
      onSave: () {
        final home = _homeId;
        final away = _awayId;
        if (home == null || away == null || home == away) return;
        widget.onSubmit(
          MatchFormValues(
            homeTeamId: home,
            awayTeamId: away,
            matchDate: _date,
            location: widget.match?.location ?? '',
          ),
        );
      },
      fields: [
        DropdownButtonFormField<String>(
          initialValue: _homeId,
          isExpanded: true,
          decoration: AppInputDecoration.standard(
            LocaleKeys.admin_events_report_col_home.tr(),
          ),
          items: [
            for (final team in widget.teams)
              DropdownMenuItem(
                value: team.id,
                child: Text(team.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => setState(() {
            _homeId = id;
            if (_awayId == id) {
              _awayId = widget.teams
                  .where((team) => team.id != id)
                  .firstOrNull
                  ?.id;
            }
          }),
        ),
        DropdownButtonFormField<String>(
          initialValue: _awayId,
          isExpanded: true,
          decoration: AppInputDecoration.standard(
            LocaleKeys.admin_events_report_col_away.tr(),
          ),
          items: [
            for (final team in widget.teams.where((team) => team.id != _homeId))
              DropdownMenuItem(
                value: team.id,
                child: Text(team.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => setState(() => _awayId = id),
        ),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text(
            '${LocaleKeys.admin_events_form_pick_date.tr()}: ${MaterialLocalizations.of(context).formatFullDate(_date)}',
          ),
        ),
      ],
    );
  }
}

class _ResultFormSheet extends StatefulWidget {
  final String homeName;
  final String awayName;
  final bool penaltiesEnabled;
  final MatchModel match;
  final ValueChanged<
    ({String home, String away, String homePenalties, String awayPenalties})
  >
  onSubmit;

  const _ResultFormSheet({
    required this.homeName,
    required this.awayName,
    required this.penaltiesEnabled,
    required this.match,
    required this.onSubmit,
  });

  @override
  State<_ResultFormSheet> createState() => _ResultFormSheetState();
}

class _ResultFormSheetState extends State<_ResultFormSheet> {
  late final _home = TextEditingController(
    text: widget.match.homeScore?.toString(),
  );
  late final _away = TextEditingController(
    text: widget.match.awayScore?.toString(),
  );
  late final _homePenalties = TextEditingController(
    text: widget.match.homePenaltyScore?.toString(),
  );
  late final _awayPenalties = TextEditingController(
    text: widget.match.awayPenaltyScore?.toString(),
  );

  @override
  void dispose() {
    _home.dispose();
    _away.dispose();
    _homePenalties.dispose();
    _awayPenalties.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdminFormSheetFrame(
    title: LocaleKeys.admin_events_report_col_score.tr(),
    isSaving: false,
    onSave: () => widget.onSubmit((
      home: _home.text,
      away: _away.text,
      homePenalties: _homePenalties.text,
      awayPenalties: _awayPenalties.text,
    )),
    fields: [
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _home,
              keyboardType: TextInputType.number,
              decoration: AppInputDecoration.standard(widget.homeName),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: TextField(
              controller: _away,
              keyboardType: TextInputType.number,
              decoration: AppInputDecoration.standard(widget.awayName),
            ),
          ),
        ],
      ),
      if (widget.penaltiesEnabled) ...[
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _homePenalties,
                keyboardType: TextInputType.number,
                decoration: AppInputDecoration.standard(
                  _penaltyLabel(widget.homeName),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                controller: _awayPenalties,
                keyboardType: TextInputType.number,
                decoration: AppInputDecoration.standard(
                  _penaltyLabel(widget.awayName),
                ),
              ),
            ),
          ],
        ),
      ],
    ],
  );

  String _penaltyLabel(String teamName) => LocaleKeys
      .admin_championship_bracket_penalties_result
      .tr(namedArgs: {'score': teamName});
}

class _MatchEventsSheet extends StatefulWidget {
  final MatchModel match;

  const _MatchEventsSheet({required this.match});

  @override
  State<_MatchEventsSheet> createState() => _MatchEventsSheetState();
}

class _MatchEventsSheetState extends State<_MatchEventsSheet> {
  late final MatchEventsNotifier _notifier = MatchEventsNotifier(
    match: widget.match,
  )..load();

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  String get _teamName => _notifier.side == MatchSide.home
      ? widget.match.homeTeamName ??
            LocaleKeys.admin_events_report_col_home.tr()
      : widget.match.awayTeamName ??
            LocaleKeys.admin_events_report_col_away.tr();

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ListenableBuilder(
      listenable: _notifier,
      builder: (context, _) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.lg,
          AppSpacing.page,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                LocaleKeys.admin_event_matches_actions_events.tr(),
                style: AppTextStyles.sectionTitle.copyWith(
                  color: context.palette.ink,
                ),
              ),
              if (_notifier.timelineErrorKey != null)
                TextButton(
                  onPressed: _notifier.reloadTimeline,
                  child: Text(_notifier.timelineErrorKey!.tr()),
                ),
              for (final event in _notifier.events) _eventLine(event),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (final type in MatchEventType.values)
                    ChoiceChip(
                      label: Text(type.translationKey.tr()),
                      selected: _notifier.type == type,
                      onSelected: (_) => _notifier.selectType(type),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<MatchSide>(
                segments: [
                  ButtonSegment(
                    value: MatchSide.home,
                    label: Text(
                      widget.match.homeTeamName ??
                          LocaleKeys.admin_events_report_col_home.tr(),
                    ),
                  ),
                  ButtonSegment(
                    value: MatchSide.away,
                    label: Text(
                      widget.match.awayTeamName ??
                          LocaleKeys.admin_events_report_col_away.tr(),
                    ),
                  ),
                ],
                selected: {_notifier.side},
                onSelectionChanged: (selection) =>
                    _notifier.selectSide(selection.first),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (_notifier.isLoadingRoster)
                const LinearProgressIndicator()
              else if (_notifier.rosterErrorKey != null)
                TextButton(
                  onPressed: () => _notifier.selectSide(_notifier.side),
                  child: Text(_notifier.rosterErrorKey!.tr()),
                )
              else
                _playerPicker(),
              if (_notifier.isSubstitution) _replacedPlayerPicker(),
              if (_notifier.formFailure != null)
                Text(
                  describeMatchEventFailure(
                    _notifier.formFailure!,
                    fallbackKey: LocaleKeys.admin_common_save_error,
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _notifier.isSaving || !_notifier.canRecord
                    ? null
                    : _record,
                icon: const Icon(Icons.add),
                label: Text(_submitKey.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _submitKey => switch (_notifier.type) {
    MatchEventType.goal => LocaleKeys.admin_event_matches_events_submit_goal,
    MatchEventType.assist =>
      LocaleKeys.admin_event_matches_events_submit_assist,
    MatchEventType.yellowCard =>
      LocaleKeys.admin_event_matches_events_submit_yellow_card,
    MatchEventType.redCard =>
      LocaleKeys.admin_event_matches_events_submit_red_card,
    MatchEventType.foul => LocaleKeys.admin_event_matches_events_submit_foul,
    MatchEventType.substitution =>
      LocaleKeys.admin_event_matches_events_submit_substitution,
  };

  Widget _playerPicker() {
    final questionKey = switch (_notifier.type) {
      MatchEventType.goal =>
        LocaleKeys.admin_event_matches_events_player_questions_goal,
      MatchEventType.assist =>
        LocaleKeys.admin_event_matches_events_player_questions_assist,
      MatchEventType.yellowCard =>
        LocaleKeys.admin_event_matches_events_player_questions_yellow_card,
      MatchEventType.redCard =>
        LocaleKeys.admin_event_matches_events_player_questions_red_card,
      MatchEventType.foul =>
        LocaleKeys.admin_event_matches_events_player_questions_foul,
      MatchEventType.substitution =>
        LocaleKeys.admin_event_matches_events_player_questions_substitution_in,
    };
    return DropdownButtonFormField<String>(
      initialValue: _notifier.playerId,
      isExpanded: true,
      decoration: AppInputDecoration.standard(
        questionKey.tr(namedArgs: {'team': _teamName}),
      ),
      items: [
        for (final player in _notifier.roster)
          DropdownMenuItem(
            value: player.id,
            child: Text(player.fullName, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (id) {
        if (id != null) _notifier.selectPlayer(id);
      },
    );
  }

  Widget _replacedPlayerPicker() => DropdownButtonFormField<String>(
    initialValue: _notifier.replacedPlayerId,
    isExpanded: true,
    decoration: AppInputDecoration.standard(
      LocaleKeys.admin_event_matches_events_errors_replaced_player_required
          .tr(),
    ),
    items: [
      for (final player in _notifier.roster.where(
        (player) => player.id != _notifier.playerId,
      ))
        DropdownMenuItem(
          value: player.id,
          child: Text(player.fullName, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (id) {
      if (id != null) _notifier.selectReplacedPlayer(id);
    },
  );

  Widget _eventLine(MatchEventModel event) {
    final name =
        event.playerName ??
        LocaleKeys.admin_teams_stats_players_unknown_player.tr();
    final replaced = event.replacedPlayerName;
    return ListTile(
      dense: true,
      leading: Icon(event.type?.icon ?? Icons.sports_outlined),
      title: Text(
        '${event.type?.translationKey.tr() ?? LocaleKeys.admin_events_no_status.tr()} · $name${replaced == null ? '' : ' · $replaced'}',
      ),
      subtitle: event.minute == null ? null : Text('${event.minute}'),
      trailing: IconButton(
        tooltip: LocaleKeys.admin_common_delete.tr(),
        onPressed: _notifier.deletingId == event.id
            ? null
            : () => _deleteEvent(event),
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }

  Future<void> _record() async {
    final succeeded = await _notifier.record();
    if (!mounted) return;
    if (succeeded) {
      AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
    } else if (_notifier.formFailure != null) {
      AppSnackbar.error(
        context,
        describeMatchEventFailure(
          _notifier.formFailure!,
          fallbackKey: LocaleKeys.admin_common_save_error,
        ),
      );
    }
  }

  Future<void> _deleteEvent(MatchEventModel event) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: LocaleKeys.admin_common_confirm_delete_title.tr(),
      confirmLabel: LocaleKeys.admin_common_delete.tr(),
      cancelLabel: LocaleKeys.admin_common_cancel.tr(),
    );
    if (!confirmed || !mounted) return;
    try {
      await _notifier.delete(event.id);
    } catch (error) {
      if (mounted) {
        AppSnackbar.error(
          context,
          describeMatchEventFailure(
            AdminFailure.of(error),
            fallbackKey: LocaleKeys.admin_common_delete_error,
          ),
        );
      }
    }
  }
}
