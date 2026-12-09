import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_list_rules.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_status.dart';
import 'package:sport_platform/modules/admin/teams/domain/roster_rules.dart';
import 'package:sport_platform/modules/admin/teams/presentation/providers/team_invite_notifier.dart';
import 'package:sport_platform/modules/admin/teams/presentation/providers/team_roster_notifier.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/shared/widgets/filter_chips.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

class TeamRosterPage extends StatefulWidget {
  final TeamModel team;

  const TeamRosterPage({super.key, required this.team});

  @override
  State<TeamRosterPage> createState() => _TeamRosterPageState();
}

class _TeamRosterPageState extends State<TeamRosterPage> {
  late final _notifier = TeamRosterNotifier(team: widget.team);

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

  Future<void> _invite() async {
    if (isTeamInactive(widget.team)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LocaleKeys.admin_teams_players_add_team_inactive.tr()),
        ),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _TeamInviteSheet(
        team: widget.team,
        onInvited: _notifier.reload,
      ),
    );
  }

  Future<void> _change(
    Future<void> Function() action, {
    required String successMessage,
    required String errorKey,
  }) async {
    await runAdminAction(
      context,
      action,
      successMessage: successMessage,
      errorMessage: (failure) =>
          describeFailure(failure, fallbackKey: errorKey),
      errorFallbackKey: errorKey,
    );
  }

  Future<void> _remove(RosterRow row) async {
    final warning = row.isCaptain
        ? LocaleKeys.admin_teams_players_remove_warning_captain.tr()
        : LocaleKeys.admin_teams_players_remove_warning.tr();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(LocaleKeys.admin_teams_players_remove_title.tr()),
        content: Text(
          '${LocaleKeys.admin_teams_players_remove_confirm.tr(namedArgs: {
            'player': row.fullName,
            'team': widget.team.name,
          })}\n\n$warning',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(LocaleKeys.admin_common_cancel.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(LocaleKeys.admin_teams_players_remove_confirm_button.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _change(
      () => _notifier.removeFromTeam(row),
      successMessage: LocaleKeys.admin_teams_players_messages_removed.tr(
        namedArgs: {'player': row.fullName, 'team': widget.team.name},
      ),
      errorKey: LocaleKeys.admin_teams_players_errors_remove,
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(
            title: LocaleKeys.admin_teams_players_title.tr(
              namedArgs: {'name': widget.team.name},
            ),
            onBack: () => Navigator.of(context).maybePop(),
            trailing: IconButton(
              tooltip: LocaleKeys.admin_teams_players_add_title.tr(),
              onPressed: _invite,
              icon: const Icon(Icons.person_add_alt_1),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _notifier,
              builder: (_, _) => _buildBody(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final rows = _notifier.visibleRows;
    final counts = _notifier.counts;
    final statusFilter = _notifier.statusFilter;
    final isFilteredEmpty = rows.isEmpty && counts.total > 0;
    return Column(
      children: [
        if (counts.total > 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: FilterChips<TeamPlayerStatus?>(
              selected: statusFilter,
              onSelected: _notifier.filterByStatus,
              items: [
                FilterChipItem(
                  value: null,
                  label: LocaleKeys.admin_common_all.tr(),
                  count: counts.total,
                ),
                for (final status in TeamPlayerStatus.values)
                  FilterChipItem(
                    value: status,
                    label: status.translationKey.tr(),
                    count: counts.of(status),
                  ),
              ],
            ),
          ),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: rows.isEmpty,
            emptyState: isFilteredEmpty
                ? AdminAsyncBody.empty(
                    icon: Icons.search_off,
                    title: LocaleKeys.admin_common_no_results.tr(),
                    subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
                  )
                : AdminAsyncBody.empty(
                    icon: Icons.people_outline,
                    title: LocaleKeys.admin_teams_players_empty_title.tr(),
                    subtitle: LocaleKeys.admin_teams_players_empty_subtitle.tr(),
                    onCreate: _invite,
                    createLabel: LocaleKeys.admin_teams_players_add_title.tr(),
                  ),
            child: RefreshIndicator(
              onRefresh: _notifier.reload,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  0,
                  AppSpacing.page,
                  AppSpacing.listBottom,
                ),
                children: [
                  for (final row in rows) ...[
                    _playerCard(row),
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

  Widget _playerCard(RosterRow row) {
    final palette = context.palette;
    final isBusy = _notifier.changingPlayerId == row.player.id;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(row.fullName, style: AppTextStyles.cardTitle),
                ),
                if (isBusy)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  PopupMenuButton<_RosterAction>(
                    onSelected: (action) => _runPlayerAction(row, action),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _RosterAction.captain,
                        child: Text(
                          row.isCaptain
                              ? LocaleKeys.admin_teams_players_actions_remove_captain.tr()
                              : LocaleKeys.admin_teams_players_actions_designate_captain.tr(),
                        ),
                      ),
                      PopupMenuItem(
                        value: _RosterAction.teamAdmin,
                        child: Text(
                          row.isTeamAdmin
                              ? LocaleKeys.admin_teams_players_actions_remove_team_admin.tr()
                              : LocaleKeys.admin_teams_players_actions_designate_team_admin.tr(),
                        ),
                      ),
                      PopupMenuItem(
                        value: _RosterAction.status,
                        child: Text(
                          row.status == TeamPlayerStatus.active
                              ? LocaleKeys.admin_teams_players_actions_deactivate.tr()
                              : LocaleKeys.admin_teams_players_actions_activate.tr(),
                        ),
                      ),
                      PopupMenuItem(
                        value: _RosterAction.remove,
                        child: Text(LocaleKeys.admin_teams_players_actions_remove.tr()),
                      ),
                    ],
                  ),
              ],
            ),
            Text(row.player.email, style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                StatusPill(
                  label: row.status?.translationKey.tr() ??
                      row.player.status ??
                      LocaleKeys.admin_teams_no_status.tr(),
                  tone: row.status?.tone ?? StatusTone.mute,
                ),
                if (row.isCaptain)
                  StatusPill(
                    label: LocaleKeys.admin_teams_players_badge_captain.tr(),
                    tone: StatusTone.info,
                  ),
                if (row.isTeamAdmin)
                  StatusPill(
                    label: LocaleKeys.admin_teams_players_badge_team_admin.tr(),
                    tone: StatusTone.info,
                  ),
                if (row.isIneligible)
                  StatusPill(
                    label: LocaleKeys.admin_teams_players_badge_not_eligible.tr(),
                    tone: StatusTone.warn,
                  ),
              ],
            ),
            if (row.ineligibilityKey != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  row.ineligibilityKey!.tr(),
                  style: AppTextStyles.caption.copyWith(color: palette.warnInk),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _runPlayerAction(RosterRow row, _RosterAction action) async {
    switch (action) {
      case _RosterAction.captain:
        await _change(
          () => _notifier.toggleCaptain(row),
          successMessage: LocaleKeys.admin_teams_players_messages_updated.tr(),
          errorKey: LocaleKeys.admin_teams_players_errors_captain,
        );
      case _RosterAction.teamAdmin:
        await _change(
          () => _notifier.toggleTeamAdmin(row),
          successMessage: LocaleKeys.admin_teams_players_messages_updated.tr(),
          errorKey: LocaleKeys.admin_teams_players_errors_team_admin,
        );
      case _RosterAction.status:
        await _change(
          () => _notifier.toggleStatus(row),
          successMessage: LocaleKeys.admin_teams_players_messages_updated.tr(),
          errorKey: LocaleKeys.admin_teams_players_errors_status,
        );
      case _RosterAction.remove:
        await _remove(row);
    }
  }
}

enum _RosterAction { captain, teamAdmin, status, remove }

class _TeamInviteSheet extends StatefulWidget {
  final TeamModel team;
  final Future<void> Function() onInvited;

  const _TeamInviteSheet({required this.team, required this.onInvited});

  @override
  State<_TeamInviteSheet> createState() => _TeamInviteSheetState();
}

class _TeamInviteSheetState extends State<_TeamInviteSheet> {
  late final _notifier = TeamInviteNotifier(team: widget.team);
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _notifier.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (!_formKey.currentState!.validate()) return;
    await _notifier.search(_email.text);
  }

  Future<void> _submit() async {
    final action = _notifier.status == InviteLookupStatus.found
        ? _notifier.inviteFoundPlayer
        : _notifier.inviteUnregisteredEmail;
    final successKey = _notifier.status == InviteLookupStatus.found
        ? LocaleKeys.admin_teams_players_add_invited_player
        : LocaleKeys.admin_teams_players_add_invited;
    final args = _notifier.status == InviteLookupStatus.found
        ? {
            'name': _notifier.player?.fullName ?? '',
            'team': widget.team.name,
          }
        : {'email': _notifier.searchedEmail};
    try {
      await action();
      await widget.onInvited();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successKey.tr(namedArgs: args))),
        );
      }
    } catch (error) {
      if (mounted) {
        final failure = AdminFailure.of(error);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              describeFailure(
                failure,
                fallbackKey: LocaleKeys.admin_teams_players_add_errors_invite,
              ),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ListenableBuilder(
      listenable: _notifier,
      builder: (_, _) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  LocaleKeys.admin_teams_players_add_title.tr(),
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(LocaleKeys.admin_teams_players_add_hint.tr()),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.admin_teams_players_add_email_label.tr(),
                    hintText: LocaleKeys.admin_teams_players_add_email_placeholder.tr(),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                        ? null
                        : LocaleKeys.admin_teams_players_add_email_invalid.tr();
                  },
                  onChanged: (_) => _notifier.emailEdited(),
                  onFieldSubmitted: (_) => _search(),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: _notifier.isSearching ? null : _search,
                  child: _notifier.isSearching
                      ? const CircularProgressIndicator()
                      : Text(LocaleKeys.admin_teams_players_add_search.tr()),
                ),
                if (_notifier.lookupErrorKey != null)
                  Text(_notifier.lookupErrorKey!.tr()),
                if (_notifier.status == InviteLookupStatus.notFound)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          LocaleKeys.admin_teams_players_add_not_found.tr(
                            namedArgs: {
                              'email': _notifier.searchedEmail,
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          LocaleKeys.admin_teams_players_add_not_found_hint
                              .tr(),
                        ),
                      ],
                    ),
                  ),
                if (_notifier.status == InviteLookupStatus.found)
                  _InvitePlayerDetails(notifier: _notifier),
                if ((_notifier.status == InviteLookupStatus.found &&
                        _notifier.membership !=
                            TeamPlayerMembership.inThisTeam) ||
                    _notifier.status == InviteLookupStatus.notFound) ...[
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: _notifier.isSubmitting ? null : _submit,
                    child: _notifier.isSubmitting
                        ? const CircularProgressIndicator()
                        : Text(LocaleKeys.admin_teams_players_add_invite.tr()),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InvitePlayerDetails extends StatelessWidget {
  final TeamInviteNotifier notifier;

  const _InvitePlayerDetails({required this.notifier});

  @override
  Widget build(BuildContext context) {
    final player = notifier.player;
    if (player == null) return const SizedBox.shrink();
    final membership = notifier.membership;
    final String message;
    final Map<String, String> args;
    switch (membership) {
      case TeamPlayerMembership.inThisTeam:
        message = LocaleKeys.admin_teams_players_add_membership_in_this_team;
        args = const {};
      case TeamPlayerMembership.inAnotherTeam:
        message =
            LocaleKeys.admin_teams_players_add_membership_in_another_team;
        args = {'team': notifier.teamToReplaceName};
      case TeamPlayerMembership.inAnotherOrganizationTeam:
        final names = notifier.otherOrganizationTeamNames;
        message = names.isEmpty
            ? LocaleKeys.admin_teams_players_add_membership_in_another_organization_team
            : LocaleKeys.admin_teams_players_add_membership_in_other_organization_named;
        args = names.isEmpty ? const {} : {'teams': names};
      case TeamPlayerMembership.withoutTeam:
        message = LocaleKeys.admin_teams_players_add_membership_without_team;
        args = const {};
      case null:
        return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Text(
        '${
          player.fullName
        }\n${message.tr(namedArgs: args)}',
        style: AppTextStyles.secondary,
      ),
    );
  }
}
