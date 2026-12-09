import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/settings/domain/setting_key.dart';
import 'package:sport_platform/modules/admin/settings/domain/setting_rule.dart';
import 'package:sport_platform/modules/admin/settings/domain/settings_draft.dart';
import 'package:sport_platform/modules/admin/settings/domain/settings_error_code.dart';
import 'package:sport_platform/modules/admin/settings/domain/settings_scope.dart';
import 'package:sport_platform/modules/admin/settings/presentation/providers/settings_notifier.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';

class SettingsPage extends StatefulWidget {
  final MenuItemModel item;

  const SettingsPage({super.key, required this.item});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _notifier = SettingsNotifier();
  final Map<SettingKey, TextEditingController> _numberControllers = {
    for (final rule in settingRules)
      if (rule.control == SettingControl.number)
        rule.key: TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _notifier.addListener(_syncNumberControllers);
    _notifier.load();
  }

  @override
  void dispose() {
    _notifier.removeListener(_syncNumberControllers);
    _notifier.dispose();
    for (final controller in _numberControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      headerAction: IconButton(
        tooltip: LocaleKeys.admin_common_retry.tr(),
        onPressed: _notifier.isLoading ? null : _notifier.load,
        icon: const Icon(Icons.refresh),
      ),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (_, _) => _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final failure = _notifier.loadFailure;
    final settings = _notifier.settings;
    return AdminAsyncBody(
      isLoading: _notifier.isLoading && settings == null,
      errorMessage: failure == null
          ? null
          : describeFailure(
              failure,
              fallbackKey: LocaleKeys.admin_settings_errors_load,
            ),
      onRetry: _notifier.load,
      isEmpty: settings == null,
      emptyState: const SizedBox.shrink(),
      child: settings == null ? const SizedBox.shrink() : _buildSettings(),
    );
  }

  void _syncNumberControllers() {
    final draft = _notifier.draft;
    if (draft == null) return;
    for (final entry in _numberControllers.entries) {
      final text = draft.numberText(entry.key);
      if (entry.value.text == text) continue;
      entry.value.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  Widget _buildSettings() {
    final palette = context.palette;
    final draft = _notifier.draft!;
    final settings = _notifier.settings!;
    final scope = getSettingsScope(
      settings,
      isPlatformOwner: UserSession.current?.isPlatformOwner == true,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.listBottom,
      ),
      children: [
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: palette.ink3),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  scope.translationKey.tr(),
                  style: AppTextStyles.secondary.copyWith(color: palette.ink),
                ),
              ),
            ],
          ),
        ),
        if (_notifier.saveFailure case final failure?) ...[
          const SizedBox(height: AppSpacing.sm),
          _FailureNotice(message: _saveFailureText(failure)),
        ],
        for (final section in sectionsWithRules()) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.sm,
            ),
            child: Text(
              section.titleKey.tr().toUpperCase(),
              style: AppTextStyles.caption.copyWith(
                color: palette.ink3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final rule in rulesOfSection(section))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(child: _buildRule(rule, draft)),
            ),
        ],
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              onPressed:
                  _notifier.isSaving ||
                      !_notifier.hasUnsavedChanges ||
                      !draft.isValid
                  ? null
                  : _save,
              icon: _notifier.isSaving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(LocaleKeys.admin_settings_actions_save.tr()),
            ),
            OutlinedButton(
              onPressed: _notifier.isSaving || !_notifier.hasUnsavedChanges
                  ? null
                  : _notifier.discard,
              child: Text(LocaleKeys.admin_settings_actions_discard.tr()),
            ),
            if (_notifier.hasUnsavedChanges)
              Text(
                LocaleKeys.admin_settings_unsaved.tr(),
                style: AppTextStyles.caption.copyWith(color: palette.ink3),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildRule(SettingRule rule, SettingsDraft draft) {
    final palette = context.palette;
    if (rule.control == SettingControl.toggle) {
      return SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        value: draft.flag(rule.key),
        onChanged: (value) => _notifier.updateFlag(rule.key, value),
        title: Text(
          rule.labelKey.tr(),
          style: AppTextStyles.cardTitle.copyWith(color: palette.ink),
        ),
        subtitle: Text('${rule.hintKey.tr()} · ${rule.effect.labelKey.tr()}'),
      );
    }

    final problem = draft.problemOf(rule.key);
    final limits = rule.limits!;
    final label = rule.labelKey.tr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.cardTitle.copyWith(color: palette.ink),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _numberControllers[rule.key],
                keyboardType: const TextInputType.numberWithOptions(
                  signed: false,
                ),
                onChanged: (text) => _notifier.updateNumber(rule.key, text),
                decoration: InputDecoration(
                  suffixText: rule.unitKey?.tr(),
                  errorText: problem == null
                      ? null
                      : formatFieldError(label, problem.reasonKey.tr()),
                  helperText:
                      '${rule.hintKey.tr()} · ${rule.effect.labelKey.tr()}',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              '${limits.min}–${limits.max}',
              style: AppTextStyles.caption.copyWith(color: palette.ink3),
            ),
          ],
        ),
      ],
    );
  }

  String _saveFailureText(AdminFailure failure) {
    final code = failure.firstOf(
      SettingsErrorCode.values,
      (value) => value.apiCode,
    );
    if (code != null) return code.reasonKey.tr();
    return describeFailure(
      failure,
      fallbackKey: LocaleKeys.admin_settings_errors_save,
    );
  }

  Future<void> _save() async {
    await _notifier.save();
    if (!mounted) return;
    if (_notifier.saveFailure == null)
      AppSnackbar.success(
        context,
        LocaleKeys.admin_settings_messages_saved.tr(),
      );
  }
}

class _FailureNotice extends StatelessWidget {
  final String message;

  const _FailureNotice({required this.message});

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        Icon(Icons.error_outline, color: context.palette.liveInk),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(message)),
      ],
    ),
  );
}
