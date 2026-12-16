import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/payment_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/billing_requests.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_edit_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_tier.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_expiry_rules.dart';
import 'package:sport_platform/modules/admin/billing/presentation/billing_wording.dart';
import 'package:sport_platform/modules/admin/billing/presentation/providers/billing_notifier.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/billing_notice.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/confirm_change_panel.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/expiry_label.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/free_and_adjust_forms.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/payment_tile.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_activation_form.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/filter_chips.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// «Gestionar» una organización (solo el propietario): ver su plan, activar un plan de pago con su fecha, pasarla a Gratis,
/// corregir días y ver sus últimos pagos. Cada cambio pregunta «¿Estás seguro?» dentro de la misma hoja antes de enviarse.
/// Devuelve el id de la organización si el propietario pidió ver todos sus pagos.
class SubscriptionManageSheet extends StatefulWidget {
  final OrganizationSubscriptionModel subscription;
  final BillingNotifier notifier;
  final String locale;

  const SubscriptionManageSheet({super.key, required this.subscription, required this.notifier, required this.locale});

  static Future<String?> show(
    BuildContext context, {
    required OrganizationSubscriptionModel subscription,
    required BillingNotifier notifier,
    required String locale,
  }) {
    return showAdminFormSheet<String>(
      context,
      builder: (_) => SubscriptionManageSheet(subscription: subscription, notifier: notifier, locale: locale),
    );
  }

  @override
  State<SubscriptionManageSheet> createState() => _SubscriptionManageSheetState();
}

class _SubscriptionManageSheetState extends State<SubscriptionManageSheet> {
  late OrganizationSubscriptionModel _subscription = widget.subscription;

  /// El plan que se está configurando: el que ya tiene si es de pago, o Pro si está en Gratis.
  late PlanTier _plan = widget.subscription.plan.isPaid ? widget.subscription.plan : PlanTier.pro;
  PendingBillingChange? _pending;
  bool _isBusy = false;
  String? _errorMessage;
  List<PaymentModel>? _history;

  /// Cambia al aplicar un cambio, para que los formularios vuelvan a arrancar desde el plan nuevo.
  int _formEpoch = 0;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final page = await widget.notifier.readHistory(_subscription.organizationId);
      if (mounted) setState(() => _history = page.content);
    } catch (error, stackTrace) {
      AppLogger.error('SubscriptionManageSheet._loadHistory', error, stackTrace);
      if (mounted) setState(() => _history = const []);
    }
  }

  void _askToConfirm(PendingBillingChange change) => setState(() {
    _pending = change;
    _errorMessage = null;
  });

  String _fallbackKeyOf(PendingBillingChange change) => switch (change) {
    ActivatePlanChange() => LocaleKeys.admin_billing_manage_errors_payment,
    SwitchToFreeChange() => LocaleKeys.admin_billing_manage_errors_free,
    AdjustCoverageChange() => LocaleKeys.admin_billing_manage_errors_adjust,
  };

  Future<void> _confirm() async {
    final change = _pending;
    if (change == null) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      final updated = await widget.notifier.applyChange(_subscription.organizationId, change);
      if (!mounted) return;
      AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
      setState(() {
        _subscription = updated;
        _pending = null;
        _isBusy = false;
        _formEpoch++;
      });
      await _loadHistory();
    } catch (error, stackTrace) {
      AppLogger.error('SubscriptionManageSheet._confirm', error, stackTrace);
      if (!mounted) return;
      setState(() {
        _pending = null;
        _isBusy = false;
        _errorMessage = describeBillingFailure(AdminFailure.of(error), fallbackKey: _fallbackKeyOf(change));
      });
    }
  }

  BillingConfirmation _confirmationOf(PendingBillingChange change) {
    final currency = widget.notifier.catalog?.offerOf(_plan)?.price?.currency ?? defaultPlanCurrency;
    return buildBillingConfirmation(change, organizationName: _subscription.organizationName, currency: currency, locale: widget.locale);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final pending = _pending;
    final expiry = buildExpiryView(_subscription, widget.notifier.today);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.snug, AppSpacing.xl, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              LocaleKeys.admin_billing_manage_title.tr(namedArgs: {'name': _subscription.organizationName}),
              style: AppTextStyles.sectionTitle.copyWith(color: palette.ink),
            ),
          ),
          _buildCurrentPlan(palette, expiry),
          const SizedBox(height: AppSpacing.lg),
          Text(LocaleKeys.admin_billing_manage_choose_plan.tr(), style: AppTextStyles.overline.copyWith(color: palette.ink3)),
          const SizedBox(height: AppSpacing.sm),
          FilterChips<PlanTier>(
            padding: EdgeInsets.zero,
            items: [for (final tier in PlanTier.listed) FilterChipItem(value: tier, label: tier.translationKey.tr())],
            selected: _plan,
            onSelected: (tier) => setState(() {
              _plan = tier;
              _pending = null;
              _errorMessage = null;
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Los formularios siguen montados mientras se confirma, para no perder lo escrito si se cancela.
          Visibility(visible: pending == null, maintainState: true, child: _buildForm()),
          if (pending != null) ConfirmChangePanel(confirmation: _confirmationOf(pending), isBusy: _isBusy, onConfirm: _confirm, onCancel: () => setState(() => _pending = null)),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(_errorMessage!, style: AppTextStyles.secondary.copyWith(color: palette.liveInk)),
            ),
          const SizedBox(height: AppSpacing.lg),
          if (_plan.isPaid)
            Visibility(
              visible: pending == null,
              maintainState: true,
              child: CoverageAdjustForm(key: ValueKey('adjust-$_formEpoch'), isBusy: _isBusy, onSubmit: _askToConfirm),
            ),
          _buildHistory(palette),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(LocaleKeys.admin_billing_manage_close.tr())),
        ],
      ),
    );
  }

  Widget _buildCurrentPlan(AppPalette palette, SubscriptionExpiryView expiry) {
    final overrideNote = _subscription.overrideNote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(LocaleKeys.admin_billing_manage_current_title.tr(), style: AppTextStyles.overline.copyWith(color: palette.ink3)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            StatusPill(label: _subscription.plan.translationKey.tr(), tone: _subscription.plan.tone),
            StatusPill(label: _subscription.state.translationKey.tr(), tone: _subscription.state.tone),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ExpiryLabel(expiry: expiry, locale: widget.locale),
        if (overrideNote != null && overrideNote.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(LocaleKeys.admin_billing_manage_override_note.tr(namedArgs: {'note': overrideNote}), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
        ],
        if (_subscription.state.isForcedByHand && _subscription.plan.isPaid) ...[
          const SizedBox(height: AppSpacing.sm),
          BillingNotice(message: LocaleKeys.admin_billing_manage_forced_pro_notice.tr(), tone: StatusTone.warn),
        ],
      ],
    );
  }

  Widget _buildForm() {
    if (!_plan.isPaid) return FreeSwitchForm(key: ValueKey('free-$_formEpoch'), isBusy: _isBusy, onSubmit: _askToConfirm);
    return PlanActivationForm(
      key: ValueKey('activate-${_plan.apiCode}-$_formEpoch'),
      subscription: _subscription,
      plan: _plan,
      price: widget.notifier.catalog?.offerOf(_plan)?.price,
      today: widget.notifier.today,
      graceDays: widget.notifier.catalog?.graceDays ?? 0,
      locale: widget.locale,
      isBusy: _isBusy,
      onSubmit: _askToConfirm,
    );
  }

  Widget _buildHistory(AppPalette palette) {
    final history = _history;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(LocaleKeys.admin_billing_manage_history_title.tr(), style: AppTextStyles.overline.copyWith(color: palette.ink3)),
        const SizedBox(height: AppSpacing.sm),
        if (history == null)
          const LinearProgressIndicator()
        else if (history.isEmpty)
          Text(LocaleKeys.admin_billing_manage_history_empty.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2))
        else ...[
          for (final payment in history)
            Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: PaymentTile(payment: payment, locale: widget.locale)),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(_subscription.organizationId),
              child: Text(LocaleKeys.admin_billing_manage_history_all.tr()),
            ),
          ),
        ],
      ],
    );
  }
}
