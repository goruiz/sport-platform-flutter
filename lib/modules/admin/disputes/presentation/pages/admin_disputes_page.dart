import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/disputes/data/datasource/admin_disputes_service.dart';
import 'package:sport_platform/modules/admin/disputes/data/models/admin_dispute_model.dart';
import 'package:sport_platform/modules/admin/disputes/domain/dispute_errors.dart';
import 'package:sport_platform/modules/admin/disputes/presentation/providers/admin_disputes_notifier.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';

class AdminDisputesPage extends StatefulWidget {
  final MenuItemModel item;

  const AdminDisputesPage({super.key, required this.item});

  @override
  State<AdminDisputesPage> createState() => _AdminDisputesPageState();
}

class _AdminDisputesPageState extends State<AdminDisputesPage> {
  final _notifier = AdminDisputesNotifier();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notifier.start();
  }

  @override
  void dispose() {
    _notifier.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      headerAction: IconButton(
        tooltip: LocaleKeys.admin_common_retry.tr(),
        onPressed: _notifier.isLoading ? null : _notifier.reload,
        icon: const Icon(Icons.refresh),
      ),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (_, _) => _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final page = _notifier.page;
    final failure = _notifier.loadFailure;
    return Column(
      children: [
        if (!_notifier.settingsResolved) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: _notifier.search,
                decoration: InputDecoration(
                  hintText: LocaleKeys.admin_disputes_filters_search_placeholder
                      .tr(),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: LocaleKeys.admin_common_clear_filters.tr(),
                          onPressed: () {
                            _searchController.clear();
                            _notifier.search('');
                          },
                          icon: const Icon(Icons.clear),
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildStatusFilters(),
              if (_notifier.countsFailure != null ||
                  _notifier.settingsFailure != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          LocaleKeys.admin_disputes_errors_load.tr(),
                          style: TextStyle(color: context.palette.liveInk),
                        ),
                      ),
                      if (_notifier.settingsFailure != null)
                        TextButton(
                          onPressed: _notifier.retrySettings,
                          child: Text(LocaleKeys.admin_common_retry.tr()),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading && page == null,
            errorMessage: failure == null
                ? null
                : describeFailure(
                    failure,
                    fallbackKey: LocaleKeys.admin_disputes_errors_load,
                  ),
            onRetry: _notifier.reload,
            isEmpty: page == null || page.isEmpty,
            emptyState: AdminAsyncBody.empty(
              icon: Icons.rule_folder_outlined,
              title: _notifier.searchTerm.isNotEmpty
                  ? LocaleKeys.admin_disputes_table_no_matches.tr()
                  : LocaleKeys.admin_disputes_table_empty.tr(),
              subtitle: _notifier.status == AdminDisputeStatus.open
                  ? LocaleKeys.admin_disputes_table_empty_status.tr()
                  : LocaleKeys.admin_common_no_results_hint.tr(),
            ),
            child: page == null ? const SizedBox.shrink() : _buildList(page),
          ),
        ),
        if (page?.isEmpty == false)
          AdminPaginationBar(
            firstNumber: page!.firstNumber,
            lastNumber: page.lastNumber,
            total: page.totalElements,
            hasPrevious: page.hasPrevious,
            hasNext: page.hasNext,
            isBusy: _notifier.isLoading,
            onPrevious: () => _notifier.goToPage(page.page - 1),
            onNext: () => _notifier.goToPage(page.page + 1),
          ),
      ],
    );
  }

  Widget _buildStatusFilters() {
    final counts = _notifier.counts;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _statusChoice(
            null,
            LocaleKeys.admin_disputes_filters_all,
            counts?.all,
          ),
          for (final status in AdminDisputeStatus.values)
            _statusChoice(status, _statusKey(status), counts?.countFor(status)),
        ],
      ),
    );
  }

  Widget _statusChoice(
    AdminDisputeStatus? status,
    String labelKey,
    int? count,
  ) {
    final selected = _notifier.status == status;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: ChoiceChip(
        selected: selected,
        label: Text(
          count == null ? labelKey.tr() : '${labelKey.tr()} · $count',
        ),
        onSelected: (value) {
          if (value) _notifier.setStatus(status);
        },
      ),
    );
  }

  Widget _buildList(PageResult<AdminDisputeModel> page) => RefreshIndicator(
    onRefresh: _notifier.reload,
    child: Opacity(
      opacity: _notifier.isLoading ? 0.55 : 1,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.listBottom,
        ),
        itemCount: page.content.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, index) => _DisputeCard(
          dispute: page.content[index],
          onResolve: _notifier.settingsResolved
              ? () => _resolve(page.content[index])
              : null,
        ),
      ),
    ),
  );

  Future<void> _resolve(AdminDisputeModel dispute) async {
    final resolved = await showDialog<bool>(
      context: context,
      builder: (context) => _ResolveDisputeDialog(
        dispute: dispute,
        penaltiesEnabled: _notifier.penaltiesEnabled,
      ),
    );
    if (resolved != true || !mounted) return;
    await _notifier.reload();
    if (mounted) {
      AppSnackbar.success(
        context,
        LocaleKeys.admin_disputes_messages_resolved.tr(),
      );
    }
  }

  String _statusKey(AdminDisputeStatus status) => switch (status) {
    AdminDisputeStatus.open => LocaleKeys.admin_disputes_status_open,
    AdminDisputeStatus.accepted => LocaleKeys.admin_disputes_status_accepted,
    AdminDisputeStatus.rejected => LocaleKeys.admin_disputes_status_rejected,
  };
}

class _DisputeCard extends StatelessWidget {
  final AdminDisputeModel dispute;
  final VoidCallback? onResolve;

  const _DisputeCard({required this.dispute, required this.onResolve});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final home =
        dispute.homeTeamName ??
        LocaleKeys.admin_disputes_table_unknown_team.tr();
    final away =
        dispute.awayTeamName ??
        LocaleKeys.admin_disputes_table_unknown_team.tr();
    final statusKey = switch (dispute.status) {
      AdminDisputeStatus.open => LocaleKeys.admin_disputes_status_open,
      AdminDisputeStatus.accepted => LocaleKeys.admin_disputes_status_accepted,
      AdminDisputeStatus.rejected => LocaleKeys.admin_disputes_status_rejected,
    };
    final date = dispute.createdAt == null
        ? null
        : DateFormat.yMMMd(
            context.locale.toString(),
          ).add_jm().format(dispute.createdAt!.toLocal());
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                '$home ${dispute.currentScore} $away',
                style: AppTextStyles.cardTitle.copyWith(color: palette.ink),
              ),
              Chip(label: Text(statusKey.tr())),
            ],
          ),
          if (dispute.eventName != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              dispute.eventName!,
              style: AppTextStyles.caption.copyWith(color: palette.ink3),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            dispute.reason,
            style: AppTextStyles.body.copyWith(color: palette.ink),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            LocaleKeys.admin_disputes_resolve_raised_by.tr(
              namedArgs: {
                'team':
                    dispute.teamName ??
                    LocaleKeys.admin_disputes_table_unknown_team.tr(),
                'name': dispute.openedByName ?? '—',
                'date': date ?? '—',
              },
            ),
            style: AppTextStyles.caption.copyWith(color: palette.ink2),
          ),
          if (dispute.proposedScore != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              LocaleKeys.admin_disputes_table_proposes.tr(
                namedArgs: {'score': dispute.proposedScore!},
              ),
              style: AppTextStyles.caption.copyWith(color: palette.ink3),
            ),
          ],
          if (dispute.penaltyScore != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              LocaleKeys.admin_disputes_table_penalties.tr(
                namedArgs: {'score': dispute.penaltyScore!},
              ),
              style: AppTextStyles.caption.copyWith(color: palette.ink3),
            ),
          ],
          if (dispute.status == AdminDisputeStatus.open) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.icon(
                onPressed: onResolve,
                icon: const Icon(Icons.fact_check_outlined),
                label: Text(LocaleKeys.admin_disputes_actions_resolve.tr()),
              ),
            ),
          ],
          if (dispute.resolvedByName != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                LocaleKeys.admin_disputes_table_resolved_by.tr(
                  namedArgs: {'name': dispute.resolvedByName!},
                ),
                style: AppTextStyles.caption.copyWith(color: palette.ink3),
              ),
            ),
        ],
      ),
    );
  }
}

class _ResolveDisputeDialog extends StatefulWidget {
  final AdminDisputeModel dispute;
  final bool penaltiesEnabled;

  const _ResolveDisputeDialog({
    required this.dispute,
    required this.penaltiesEnabled,
  });

  @override
  State<_ResolveDisputeDialog> createState() => _ResolveDisputeDialogState();
}

class _ResolveDisputeDialogState extends State<_ResolveDisputeDialog> {
  final _note = TextEditingController();
  final _homeScore = TextEditingController();
  final _awayScore = TextEditingController();
  final _homePenalties = TextEditingController();
  final _awayPenalties = TextEditingController();
  bool _accepted = true;
  bool _saving = false;
  String? _errorKey;

  @override
  void dispose() {
    _note.dispose();
    _homeScore.dispose();
    _awayScore.dispose();
    _homePenalties.dispose();
    _awayPenalties.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final home =
        widget.dispute.homeTeamName ??
        LocaleKeys.admin_disputes_table_unknown_team.tr();
    final away =
        widget.dispute.awayTeamName ??
        LocaleKeys.admin_disputes_table_unknown_team.tr();
    return AlertDialog(
      title: Text(LocaleKeys.admin_disputes_resolve_title.tr()),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$home ${widget.dispute.currentScore} $away',
              style: AppTextStyles.cardTitle,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(widget.dispute.reason),
            if (widget.dispute.proposedScore != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                LocaleKeys.admin_disputes_table_proposes.tr(
                  namedArgs: {'score': widget.dispute.proposedScore!},
                ),
                style: AppTextStyles.caption,
              ),
              TextButton(
                onPressed: () {
                  final parts = widget.dispute.proposedScore!.split('–');
                  _homeScore.text = parts.first;
                  _awayScore.text = parts.last;
                  setState(() {});
                },
                child: Text(
                  LocaleKeys.admin_disputes_resolve_use_proposed.tr(),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              LocaleKeys.admin_disputes_resolve_decision.tr(),
              style: AppTextStyles.sectionTitle,
            ),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(LocaleKeys.admin_disputes_resolve_accept.tr()),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(LocaleKeys.admin_disputes_resolve_reject.tr()),
                ),
              ],
              selected: {_accepted},
              onSelectionChanged: _saving
                  ? null
                  : (selection) => setState(() => _accepted = selection.first),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              (_accepted
                      ? LocaleKeys.admin_disputes_resolve_accept_hint
                      : LocaleKeys.admin_disputes_resolve_reject_hint)
                  .tr(),
            ),
            if (_accepted) ...[
              Text(LocaleKeys.admin_disputes_form_fields_corrected_score.tr()),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(child: _scoreField(_homeScore, home)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: _scoreField(_awayScore, away)),
                ],
              ),
              if (widget.penaltiesEnabled) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(LocaleKeys.admin_disputes_form_fields_penalties.tr()),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(child: _scoreField(_homePenalties, home)),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _scoreField(_awayPenalties, away)),
                  ],
                ),
              ],
            ],
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _note,
              maxLines: 3,
              maxLength: 1000,
              decoration: InputDecoration(
                labelText: LocaleKeys.admin_disputes_form_fields_note.tr(),
              ),
            ),
            if (_errorKey != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _errorKey!.tr(),
                style: TextStyle(color: context.palette.liveInk),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(LocaleKeys.admin_common_cancel.tr()),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  (_accepted
                          ? LocaleKeys.admin_disputes_resolve_submit_accept
                          : LocaleKeys.admin_disputes_resolve_submit_reject)
                      .tr(),
                ),
        ),
      ],
    );
  }

  Widget _scoreField(TextEditingController controller, String teamName) =>
      TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(signed: false),
        decoration: InputDecoration(
          labelText: LocaleKeys.admin_disputes_resolve_score_box_label.tr(
            namedArgs: {'team': teamName},
          ),
        ),
      );

  Future<void> _submit() async {
    final note = _note.text.trim();
    if (!_accepted && note.isEmpty) {
      setState(
        () => _errorKey = LocaleKeys.admin_disputes_validation_note_required,
      );
      return;
    }
    if (_accepted && !hasCompletePair(_homeScore.text, _awayScore.text)) {
      setState(
        () => _errorKey = LocaleKeys.admin_disputes_validation_score_incomplete,
      );
      return;
    }
    if (_accepted &&
        !hasCompletePair(_homePenalties.text, _awayPenalties.text)) {
      setState(
        () => _errorKey =
            LocaleKeys.admin_disputes_validation_penalties_incomplete,
      );
      return;
    }
    final scoreValues = [
      if (_accepted && _homeScore.text.trim().isNotEmpty) _homeScore,
      if (_accepted && _awayScore.text.trim().isNotEmpty) _awayScore,
      if (_accepted && _homePenalties.text.trim().isNotEmpty) _homePenalties,
      if (_accepted && _awayPenalties.text.trim().isNotEmpty) _awayPenalties,
    ];
    if (scoreValues.any(
      (controller) => parseNonNegativeInteger(controller.text) == null,
    )) {
      setState(
        () => _errorKey = LocaleKeys.admin_disputes_validation_invalid_score,
      );
      return;
    }
    setState(() {
      _saving = true;
      _errorKey = null;
    });
    final request = ResolveAdminDisputeRequest(
      accepted: _accepted,
      note: note.isEmpty ? null : note,
      homeScore: _accepted ? parseNonNegativeInteger(_homeScore.text) : null,
      awayScore: _accepted ? parseNonNegativeInteger(_awayScore.text) : null,
      homePenaltyScore: _accepted
          ? parseNonNegativeInteger(_homePenalties.text)
          : null,
      awayPenaltyScore: _accepted
          ? parseNonNegativeInteger(_awayPenalties.text)
          : null,
    );
    try {
      await AdminDisputesService().resolve(widget.dispute.id, request);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      final failure = AdminFailure.of(error);
      final code = failure.firstOf(
        DisputeErrorCode.values,
        (value) => value.apiCode,
      );
      setState(() {
        _saving = false;
        _errorKey =
            code?.translationKey ?? LocaleKeys.admin_disputes_errors_resolve;
      });
    }
  }
}
