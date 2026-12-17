import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_lock_badge.dart';
import 'package:sport_platform/modules/admin/events/domain/event_error_code.dart';
import 'package:sport_platform/modules/admin/events/domain/event_team_rules.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_registration.dart';
import 'package:sport_platform/modules/admin/events/presentation/providers/event_teams_notifier.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';
import 'package:sport_platform/shared/widgets/confirmation_dialog.dart';

class EventTeamsPanel extends StatefulWidget {
  final EventModel event;
  final VoidCallback? onChanged;

  const EventTeamsPanel({super.key, required this.event, this.onChanged});

  @override
  State<EventTeamsPanel> createState() => _EventTeamsPanelState();
}

class _EventTeamsPanelState extends State<EventTeamsPanel> {
  late final EventTeamsNotifier _notifier = EventTeamsNotifier(eventId: widget.event.id)..load();

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  Future<void> _add(TeamModel team) async {
    final succeeded = await runAdminAction(
      context,
      () async {
        await _notifier.add(team);
      },
      successMessage: LocaleKeys.admin_events_teams_added.tr(),
      errorMessage: (failure) => _failureText(failure, LocaleKeys.admin_events_teams_error_add),
      errorFallbackKey: LocaleKeys.admin_events_teams_error_add,
    );
    if (succeeded) widget.onChanged?.call();
  }

  Future<void> _addAll() async {
    final result = await _notifier.addAll();
    if (!mounted) return;
    if (result.addedCount > 0) {
      AppSnackbar.success(context, LocaleKeys.admin_events_teams_added_many.tr(namedArgs: {'count': '${result.addedCount}'}));
      widget.onChanged?.call();
    }
    if (result.error != null) {
      AppSnackbar.error(
        context,
        _failureText(AdminFailure.of(result.error!), LocaleKeys.admin_events_teams_error_add_many),
      );
    }
  }

  Future<void> _remove(EventRegistration registration) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: LocaleKeys.admin_events_teams_remove_confirm_title.tr(),
      content: '${LocaleKeys.admin_events_teams_remove_confirm.tr(namedArgs: {
        'team': registration.teamName,
      })}\n\n${LocaleKeys.admin_events_teams_remove_warning.tr()}',
      confirmLabel: LocaleKeys.admin_events_teams_remove.tr(),
      cancelLabel: LocaleKeys.admin_common_cancel.tr(),
    );
    if (!confirmed || !mounted) return;
    final succeeded = await runAdminAction(
      context,
      () => _notifier.remove(registration),
      successMessage: LocaleKeys.admin_events_teams_removed.tr(),
      errorMessage: (failure) => _failureText(failure, LocaleKeys.admin_events_teams_error_remove),
      errorFallbackKey: LocaleKeys.admin_events_teams_error_remove,
    );
    if (succeeded) widget.onChanged?.call();
  }

  String _failureText(AdminFailure failure, String fallbackKey) {
    final known = failure.firstOf(EventErrorCode.values, (code) => code.apiCode);
    return known?.translationKey.tr() ?? describeFailure(failure, fallbackKey: fallbackKey);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ListenableBuilder(
      listenable: _notifier,
      builder: (context, _) {
        if (_notifier.errorKey != null) return ErrorRetry(message: _notifier.errorKey!.tr(), onRetry: _notifier.load);
        if (_notifier.isLoading) return _skeleton();
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.listBottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(LocaleKeys.admin_events_teams_registered_title.tr(), style: AppTextStyles.sectionTitle.copyWith(color: context.palette.ink))),
                  Text('${_notifier.registrations.length}', style: AppTextStyles.cardTitle.copyWith(color: context.palette.actionInk)),
                ],
              ),
              if (_notifier.missingTeamCount > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(LocaleKeys.admin_events_teams_need_more.tr(namedArgs: {
                  'min': '2',
                  'missing': '${_notifier.missingTeamCount}',
                })),
              ],
              if (_notifier.registrations.isEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(LocaleKeys.admin_events_teams_empty.tr()),
              ] else ...[
                const SizedBox(height: AppSpacing.sm),
                for (final registration in _notifier.registrations)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: PlanLockedFade(
                      isLocked: registration.isLockedByPlan,
                      child: AppCard(
                      child: Row(
                        children: [
                          if (_notifier.logoOf(registration.teamId) case final logo? when logo.isNotEmpty)
                            CircleAvatar(backgroundImage: NetworkImage(logo), radius: 19)
                          else
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: context.palette.actionSoft,
                              child: Icon(Icons.shield_outlined, color: context.palette.actionInk),
                            ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: Text(registration.teamName, style: AppTextStyles.cardTitle.copyWith(color: context.palette.ink))),
                          if (registration.isLockedByPlan) ...[
                            PlanLockBadge(hint: LocaleKeys.admin_billing_plan_lock_teams_badge_hint.tr()),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                          IconButton(
                            tooltip: LocaleKeys.admin_events_teams_remove.tr(),
                            onPressed: _notifier.isBusy ? null : () => _remove(registration),
                            icon: const Icon(Icons.person_remove_outlined),
                          ),
                        ],
                      ),
                    ),
                    ),
                  ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(child: Text(LocaleKeys.admin_events_teams_add_title.tr(), style: AppTextStyles.sectionTitle.copyWith(color: context.palette.ink))),
                  if (_notifier.availableTeams.length > 1)
                    TextButton.icon(
                      onPressed: _notifier.isBusy ? null : _addAll,
                      icon: const Icon(Icons.group_add_outlined),
                      label: Text(LocaleKeys.admin_events_teams_add_all.tr()),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppSearchField(hint: LocaleKeys.admin_events_teams_search_hint.tr(), onChanged: _notifier.search),
              const SizedBox(height: AppSpacing.sm),
              if (_notifier.inactiveTeamCount > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(LocaleKeys.admin_events_teams_inactive_hint.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.warnInk)),
                ),
              if (_notifier.availableTeams.isEmpty) _emptyAvailableList(),
              for (final team in _notifier.availableTeams)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: _availableTeam(team),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyAvailableList() {
    final key = switch (_notifier.emptyReason) {
      EventTeamEmptyReason.noTeamsExist => LocaleKeys.admin_events_teams_no_teams,
      EventTeamEmptyReason.noSearchMatches => LocaleKeys.admin_events_teams_no_matches,
      EventTeamEmptyReason.onlyInactiveLeft => LocaleKeys.admin_events_teams_only_inactive_left,
      EventTeamEmptyReason.allRegistered => LocaleKeys.admin_events_teams_all_registered,
      null => LocaleKeys.admin_events_teams_all_registered,
    };
    return Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.md), child: Text(key.tr()));
  }

  Widget _availableTeam(TeamModel team) => AppCard(
        child: Row(
          children: [
            if (team.logoUrl case final logo? when logo.isNotEmpty)
              CircleAvatar(backgroundImage: NetworkImage(logo), radius: 19)
            else
              CircleAvatar(
                radius: 19,
                backgroundColor: context.palette.actionSoft,
                child: Icon(Icons.shield_outlined, color: context.palette.actionInk),
              ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(team.name, style: AppTextStyles.cardTitle.copyWith(color: context.palette.ink))),
            IconButton(
              tooltip: LocaleKeys.admin_events_teams_add.tr(),
              onPressed: _notifier.isBusy ? null : () => _add(team),
              icon: _notifier.busyTeamId == team.id ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      );

  Widget _skeleton() => ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          for (var index = 0; index < 4; index++) ...[
            const SkeletonBox(height: 66),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      );
}
