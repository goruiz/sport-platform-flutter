import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/billing/presentation/plan_access_helpers.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_lock_badge.dart';
import 'package:sport_platform/modules/admin/events/domain/event_browse_models.dart';
import 'package:sport_platform/modules/admin/events/domain/event_browse_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/event_error_code.dart';
import 'package:sport_platform/modules/admin/events/domain/event_progress.dart';
import 'package:sport_platform/modules/admin/events/domain/event_status_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/event_timeline.dart';
import 'package:sport_platform/modules/admin/events/presentation/providers/admin_events_notifier.dart';
import 'package:sport_platform/modules/admin/events/presentation/pages/event_workspace_page.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/event_browse_bar.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/event_form_sheet.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/event_group_card.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

class AdminEventsPage extends StatefulWidget {
  final MenuItemModel item;

  const AdminEventsPage({super.key, required this.item});

  @override
  State<AdminEventsPage> createState() => _AdminEventsPageState();
}

class _AdminEventsPageState extends State<AdminEventsPage> {
  final _notifier = AdminEventsNotifier();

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

  Future<void> _create() async {
    final saved = await EventFormSheet.show(
      context,
      formats: _notifier.formats,
      venues: _notifier.venues,
      today: _notifier.today,
      onSave: (request) async {
        final event = await _notifier.create(request);
        _notifier.focusOn(event);
      },
    );
    if (saved) refreshPlanAccess();
    if (saved && mounted) AppSnackbar.success(context, LocaleKeys.admin_common_created.tr());
  }

  Future<void> _edit(EventModel event) async {
    final saved = await EventFormSheet.show(
      context,
      event: event,
      formats: _notifier.formats,
      venues: _notifier.venues,
      today: _notifier.today,
      onSave: (request) async {
        await _notifier.update(event.id, request);
      },
    );
    if (saved) refreshPlanAccess();
    if (saved && mounted) AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
  }

  Future<void> _delete(EventModel event) async {
    final confirmed = await confirmDeletion(
      context,
      name: event.name,
      warning: LocaleKeys.admin_events_delete_warning.tr(),
    );
    if (!confirmed || !mounted) return;
    await runAdminAction(
      context,
      () => _notifier.delete(event.id),
      successMessage: LocaleKeys.admin_common_deleted.tr(),
      errorMessage: (failure) {
        final known = failure.firstOf(EventErrorCode.values, (code) => code.apiCode);
        return known?.translationKey.tr() ?? describeFailure(failure, fallbackKey: LocaleKeys.admin_common_delete_error);
      },
      errorFallbackKey: LocaleKeys.admin_common_delete_error,
    );
  }

  void _openWorkspace(EventModel event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EventWorkspacePage(event: event, notifier: _notifier),
      ),
    );
  }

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
    final steps = buildBrowseSteps(
      _notifier.selection,
      rootLabel: LocaleKeys.admin_events_browse_root.tr(),
      creatorLabel: _labelOf(
        _notifier.selectedCreatorGroup,
        LocaleKeys.admin_events_browse_creator_title,
      ),
      typeLabel: _labelOf(
        _notifier.selectedTypeGroup,
        LocaleKeys.admin_events_browse_type_title,
      ),
    );
    final filteredEmpty = _notifier.hasAnyEvent && _notifier.hasNothingToShow;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.xs),
          child: EventBrowseBar(steps: steps, onBack: _notifier.goBack, onStepTap: _notifier.goToSelection),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
          child: Row(
            children: [
              Expanded(
                child: AppSearchField(
                  hint: LocaleKeys.admin_events_search_hint.tr(),
                  onChanged: _notifier.search,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusFilter(notifier: _notifier),
            ],
          ),
        ),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: _notifier.hasNothingToShow,
            emptyState: filteredEmpty
                ? AdminAsyncBody.empty(
                    icon: Icons.search_off,
                    title: LocaleKeys.admin_common_no_results.tr(),
                    subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
                  )
                : AdminAsyncBody.empty(
                    icon: Icons.emoji_events_outlined,
                    title: LocaleKeys.admin_events_empty_title.tr(),
                    subtitle: LocaleKeys.admin_events_empty_subtitle.tr(),
                    onCreate: _create,
                    createLabel: LocaleKeys.admin_events_empty_action.tr(),
                  ),
            child: RefreshIndicator(onRefresh: _notifier.load, child: _buildItems()),
          ),
        ),
        if (_notifier.level == EventBrowseLevel.events && _notifier.sortedEvents.length > eventsPageSize) _pagination(),
      ],
    );
  }

  String _labelOf(EventGroup? group, String fallbackKey) =>
      group == null ? fallbackKey.tr() : getGroupLabel(group, (key) => key.tr());

  Widget _buildItems() {
    final level = _notifier.level;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.listBottom * 3),
      children: [
        if (level == EventBrowseLevel.creators)
          for (final group in _notifier.groups)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: EventGroupCard(group: group, icon: Icons.business_outlined, onTap: () => _notifier.pickGroup(group)),
            )
        else if (level == EventBrowseLevel.types)
          for (final group in _notifier.groups)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: EventGroupCard(group: group, icon: Icons.account_tree_outlined, onTap: () => _notifier.pickGroup(group)),
            )
        else
          for (final event in _notifier.pageOfEvents)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _EventCard(
                event: event,
                today: _notifier.today,
                progress: _notifier.progressOf(event),
                onOpen: () => _openWorkspace(event),
                onEdit: () => _edit(event),
                onDelete: () => _delete(event),
              ),
            ),
      ],
    );
  }

  Widget _pagination() {
    final count = _notifier.sortedEvents.length;
    final start = _notifier.pageIndex * eventsPageSize + 1;
    final end = (start + eventsPageSize - 1).clamp(0, count);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xs, AppSpacing.page, AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(LocaleKeys.admin_common_showing_range.tr(namedArgs: {'from': '$start', 'to': '$end', 'total': '$count'})),
          Row(
            children: [
              IconButton(
                tooltip: LocaleKeys.admin_common_previous_page.tr(),
                onPressed: _notifier.pageIndex == 0 ? null : () => _notifier.setPage(_notifier.pageIndex - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                tooltip: LocaleKeys.admin_common_next_page.tr(),
                onPressed: end >= count ? null : () => _notifier.setPage(_notifier.pageIndex + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusFilter extends StatelessWidget {
  final AdminEventsNotifier notifier;

  const _StatusFilter({required this.notifier});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<EventStatus?>(
      tooltip: LocaleKeys.admin_events_form_status.tr(),
      initialValue: notifier.statusFilter,
      onSelected: notifier.setStatusFilter,
      itemBuilder: (_) => [
        PopupMenuItem(value: null, child: Text(LocaleKeys.admin_common_all.tr())),
        for (final status in EventStatus.values)
          PopupMenuItem(value: status, child: Text(eventStatusLabelKey(status).tr())),
      ],
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Icon(notifier.statusFilter == null ? Icons.filter_list : Icons.filter_alt),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final DateTime today;
  final EventProgress? progress;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EventCard({
    required this.event,
    required this.today,
    required this.progress,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  /// Un evento fuera del plan (o con un formato que el plan no incluye) va atenuado: solo se puede borrar.
  @override
  Widget build(BuildContext context) => PlanLockedFade(isLocked: event.isUnavailable, child: _buildCard(context));

  Widget _buildCard(BuildContext context) {
    final palette = context.palette;
    final status = event.statusType;
    final timeline = describeEventTimeline(event.startDate, event.endDate, today);
    final statusTone = switch (status) {
      EventStatus.active => StatusTone.ok,
      EventStatus.upcoming => StatusTone.info,
      EventStatus.finished => StatusTone.mute,
      EventStatus.cancelled => StatusTone.mute,
      null => StatusTone.mute,
    };
    return AppCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(event.name.isEmpty ? LocaleKeys.admin_events_unnamed.tr() : event.name, style: AppTextStyles.cardTitle.copyWith(color: palette.ink))),
              PopupMenuButton<String>(
                tooltip: LocaleKeys.admin_common_actions.tr(),
                onSelected: (action) => action == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', enabled: !event.isUnavailable, child: Text(LocaleKeys.admin_common_edit.tr())),
                  PopupMenuItem(value: 'delete', child: Text(LocaleKeys.admin_common_delete.tr())),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (event.isUnavailable) PlanLockBadge(hint: LocaleKeys.admin_billing_plan_lock_events_badge_hint.tr()),
              StatusPill(
                label: status == null ? LocaleKeys.admin_events_no_status.tr() : eventStatusLabelKey(status).tr(),
                tone: statusTone,
              ),
              if (event.isPublic) StatusPill(label: LocaleKeys.admin_events_card_public.tr(), tone: StatusTone.info),
              if ((event.eventFormatName ?? event.eventTypeName)?.isNotEmpty == true)
                StatusPill(label: event.eventFormatName ?? event.eventTypeName!, tone: StatusTone.mute),
            ],
          ),
          if (timeline != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('${timeline.sentenceKey.tr()} ${timeline.when.key.tr(namedArgs: timeline.when.args)}', style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
          ],
          if (event.isUnavailable) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(LocaleKeys.admin_billing_plan_lock_events_card_note.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink2)),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(_progressText(), style: AppTextStyles.caption.copyWith(color: palette.ink2)),
          if (progress?.nextStep != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(progress!.nextStep!.kind.labelKey.tr(), style: AppTextStyles.caption.copyWith(color: palette.actionInk, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: Text(LocaleKeys.admin_events_actions_teams.tr()),
            ),
          ),
        ],
      ),
    );
  }

  String _progressText() {
    final teamCount = progress?.teamCount ?? 0;
    final matchCount = progress?.matchCount ?? 0;
    final matchesText = matchCount == 0
        ? LocaleKeys.admin_events_card_no_matches_yet.tr()
        : LocaleKeys.admin_events_card_matches_played.tr(namedArgs: {
            'played': '${progress?.playedCount ?? 0}',
            'total': '$matchCount',
          });
    return '${LocaleKeys.admin_events_card_teams_count.tr(namedArgs: {'count': '$teamCount'})} · $matchesText';
  }
}
