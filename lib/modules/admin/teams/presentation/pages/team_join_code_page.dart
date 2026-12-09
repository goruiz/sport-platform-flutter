import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_list_rules.dart';
import 'package:sport_platform/modules/admin/teams/presentation/providers/team_join_code_notifier.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';

class TeamJoinCodePage extends StatefulWidget {
  final TeamModel team;

  const TeamJoinCodePage({super.key, required this.team});

  @override
  State<TeamJoinCodePage> createState() => _TeamJoinCodePageState();
}

class _TeamJoinCodePageState extends State<TeamJoinCodePage> {
  late final _notifier = TeamJoinCodeNotifier(teamId: widget.team.id);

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

  Future<void> _generate() async {
    if (_notifier.hasCode) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(LocaleKeys.admin_teams_join_code_regenerate.tr()),
          content: Text(LocaleKeys.admin_teams_join_code_replace_warning.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(LocaleKeys.admin_common_cancel.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(LocaleKeys.admin_teams_join_code_regenerate.tr()),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    await runAdminAction(
      context,
      _notifier.generate,
      successMessage: LocaleKeys.admin_common_saved.tr(),
      errorFallbackKey: LocaleKeys.admin_teams_join_code_change_error,
    );
  }

  Future<void> _disable() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(LocaleKeys.admin_teams_join_code_disable.tr()),
        content: Text(
          LocaleKeys.admin_teams_join_code_replace_warning.tr(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(LocaleKeys.admin_common_cancel.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(LocaleKeys.admin_teams_join_code_disable.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await runAdminAction(
      context,
      _notifier.disable,
      successMessage: LocaleKeys.admin_common_saved.tr(),
      errorFallbackKey: LocaleKeys.admin_teams_join_code_change_error,
    );
  }

  Future<void> _copyCode() async {
    final code = _notifier.joinCode;
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) {
      AppSnackbar.success(
        context,
        LocaleKeys.admin_teams_join_code_copied.tr(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(
            title: LocaleKeys.admin_teams_join_code_title.tr(
              namedArgs: {'name': widget.team.name},
            ),
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _notifier,
              builder: (_, _) => AdminAsyncBody(
                isLoading: _notifier.isLoading,
                errorMessage: _notifier.errorKey?.tr(),
                onRetry: _notifier.load,
                isEmpty: false,
                emptyState: const SizedBox.shrink(),
                child: _buildContent(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final palette = context.palette;
    final inactive = isTeamInactive(widget.team);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text(widget.team.name, style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.md),
        Text(LocaleKeys.admin_teams_join_code_hint.tr()),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: palette.actionSoft,
            borderRadius: BorderRadius.circular(AppRadius.row),
          ),
          child: Center(
            child: Text(
              _notifier.joinCode ?? LocaleKeys.admin_teams_join_code_none.tr(),
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.actionInk,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_notifier.hasCode)
          OutlinedButton.icon(
            onPressed: _notifier.isWorking ? null : _copyCode,
            icon: const Icon(Icons.copy),
            label: Text(LocaleKeys.admin_teams_join_code_copy.tr()),
          ),
        if (inactive)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Text(
              LocaleKeys.admin_teams_join_code_team_inactive.tr(),
              style: AppTextStyles.secondary.copyWith(color: palette.liveInk),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          onPressed: _notifier.isWorking || inactive ? null : _generate,
          icon: const Icon(Icons.vpn_key),
          label: Text(
            _notifier.hasCode
                ? LocaleKeys.admin_teams_join_code_regenerate.tr()
                : LocaleKeys.admin_teams_join_code_generate.tr(),
          ),
        ),
        if (_notifier.hasCode) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _notifier.isWorking ? null : _disable,
            icon: const Icon(Icons.key_off),
            label: Text(LocaleKeys.admin_teams_join_code_disable.tr()),
          ),
        ],
      ],
    );
  }
}
