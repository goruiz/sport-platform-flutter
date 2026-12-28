import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_input_decoration.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/core/utils/date_formatters.dart';
import 'package:de_rebote/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:de_rebote/modules/admin/billing/data/models/plan_price_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_requests.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_term.dart';
import 'package:de_rebote/modules/admin/billing/domain/local_date_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/manual_payment_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/money_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/payment_method.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_edit_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/term_price_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';
import 'package:de_rebote/modules/admin/billing/presentation/billing_wording.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_error_code.dart';

/// El formulario para activar un plan de pago a mano: los equipos incluidos (solo en «A medida»), forma de pago, monto, último
/// día del plan (con atajos), nota y un resumen de lo que va a pasar. No envía nada: al pulsar el botón entrega el cambio
/// ([onSubmit]) y quien lo abrió pide la confirmación. Se recrea (con otra `key`) al cambiar de plan, porque el precio y la fecha mínima dependen de él.
class PlanActivationForm extends StatefulWidget {
  final OrganizationSubscriptionModel subscription;
  final PlanTier plan;

  /// El precio del plan elegido; null si el plan no lo tiene o si no se pudo leer el catálogo.
  final PlanPriceModel? price;
  final String today;
  final int graceDays;
  final String locale;
  final bool isBusy;
  final ValueChanged<PendingBillingChange> onSubmit;

  const PlanActivationForm({
    super.key,
    required this.subscription,
    required this.plan,
    required this.price,
    required this.today,
    required this.graceDays,
    required this.locale,
    required this.isBusy,
    required this.onSubmit,
  });

  @override
  State<PlanActivationForm> createState() => _PlanActivationFormState();
}

class _PlanActivationFormState extends State<PlanActivationForm> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late final _teamLimit = TextEditingController(text: _agreedTeamLimit);
  ManualPaymentMethod _method = ManualPaymentMethod.transfer;
  late String _until;
  late final String _latest = getLatestUntilDay(widget.today);
  bool _showErrors = false;

  /// Los equipos que ya tiene acordados la organización, para no volver a escribirlos al renovar.
  String get _agreedTeamLimit {
    final isSamePlan = widget.subscription.plan == widget.plan;
    return isSamePlan ? '${widget.subscription.customTeamLimit ?? ''}' : '';
  }

  int? get _typedTeamLimit => int.tryParse(_teamLimit.text.trim());

  /// Depende de los equipos escritos: acordar otro número permite conservar el último día.
  String get _earliest => getEarliestUntilDay(widget.subscription, widget.today, widget.plan, teamLimit: _typedTeamLimit);

  @override
  void initState() {
    super.initState();
    _apply(suggestPayment(widget.subscription, widget.today, widget.price, null));
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _teamLimit.dispose();
    super.dispose();
  }

  void _apply(PaymentSuggestion suggestion) {
    _until = suggestion.until;
    final amount = suggestion.amount;
    if (amount != null) _amount.text = amount.toStringAsFixed(2);
  }

  void _useShortcut(BillingTerm? term) =>
      setState(() => _apply(suggestPayment(widget.subscription, widget.today, widget.price, term)));

  Future<void> _pickUntil() async {
    final earliest = parseLocalDate(_earliest);
    final latest = parseLocalDate(_latest);
    final current = parseLocalDate(_until);
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(earliest) ? earliest : (current.isAfter(latest) ? latest : current),
      firstDate: earliest,
      lastDate: latest,
      locale: Locale(widget.locale),
    );
    if (picked != null && mounted) setState(() => _until = DateFormatters.apiDate(picked));
  }

  String? get _amountError {
    if (!_method.movesMoney || isPaymentAmountValid(parseAmount(_amount.text))) return null;
    return BillingErrorCode.amountOutOfRange.translationKey.tr();
  }

  String? get _teamLimitError =>
      !widget.plan.needsTeamLimit || isTeamLimitValid(_typedTeamLimit) ? null : BillingErrorCode.teamLimitOutOfRange.translationKey.tr();

  String? get _untilError =>
      isUntilDayValid(_until, earliest: _earliest, latest: _latest) ? null : BillingErrorCode.untilOutOfRange.translationKey.tr();

  String? get _noteError =>
      _method == ManualPaymentMethod.courtesy && _note.text.trim().isEmpty ? BillingErrorCode.noteRequired.translationKey.tr() : null;

  void _submit() {
    setState(() => _showErrors = true);
    if (_teamLimitError != null || _amountError != null || _untilError != null || _noteError != null) return;
    widget.onSubmit(
      ActivatePlanChange(
        buildManualPaymentRequest(
          plan: widget.plan,
          method: _method,
          amount: parseAmount(_amount.text),
          until: _until,
          note: _note.text,
          teamLimit: _typedTeamLimit,
        ),
      ),
    );
  }

  String _shortcutLabel(BillingTerm? term) {
    final price = widget.price;
    final label = term == null
        ? LocaleKeys.admin_billing_manage_shortcut.tr(namedArgs: {'period': describeDuration(price?.periodDays ?? defaultPlanPeriodDays, DurationUnit.day)})
        : term.translationKey.tr();
    if (price == null) return label;
    final cents = term == null ? price.amountCents : getTermAmountCents(price, term);
    final namedArgs = {'label': label, 'price': formatMoney(cents, price.currency, widget.locale)};
    final percent = term == null ? null : getTermDiscountPercent(price, term);
    if (percent == null) return LocaleKeys.admin_billing_manage_shortcut_with_price.tr(namedArgs: namedArgs);
    return LocaleKeys.admin_billing_manage_shortcut_with_saving.tr(namedArgs: {...namedArgs, 'percent': '$percent'});
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final planName = widget.plan.translationKey.tr();
    final isCourtesy = !_method.movesMoney;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.admin_billing_manage_plan_hint.tr(namedArgs: {'plan': planName}), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
        const SizedBox(height: AppSpacing.md),
        if (widget.plan.needsTeamLimit) ...[
          TextField(
            controller: _teamLimit,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: AppInputDecoration.standard(
              LocaleKeys.admin_billing_manage_team_limit.tr(),
            ).copyWith(errorText: _showErrors ? _teamLimitError : null),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        DropdownButtonFormField<ManualPaymentMethod>(
          initialValue: _method,
          decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_manage_payment_method.tr()),
          items: [for (final method in ManualPaymentMethod.values) DropdownMenuItem(value: method, child: Text(method.translationKey.tr()))],
          onChanged: widget.isBusy ? null : (method) => setState(() => _method = method ?? ManualPaymentMethod.transfer),
        ),
        const SizedBox(height: AppSpacing.md),
        if (isCourtesy)
          Text(LocaleKeys.admin_billing_manage_courtesy_hint.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2))
        else
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: AppInputDecoration.standard(
              LocaleKeys.admin_billing_manage_payment_amount.tr(namedArgs: {'currency': getPaymentCurrency(widget.price)}),
            ).copyWith(errorText: _showErrors ? _amountError : null),
            onChanged: (_) => setState(() {}),
          ),
        const SizedBox(height: AppSpacing.md),
        Text(LocaleKeys.admin_billing_manage_until.tr(), style: AppTextStyles.overline.copyWith(color: palette.ink3)),
        const SizedBox(height: AppSpacing.xs),
        OutlinedButton.icon(
          onPressed: widget.isBusy ? null : _pickUntil,
          icon: const Icon(Icons.event_outlined),
          label: Text(formatLocalDate(_until, widget.locale)),
        ),
        if (_showErrors && _untilError != null) _errorText(_untilError!, palette),
        const SizedBox(height: AppSpacing.sm),
        Text(LocaleKeys.admin_billing_manage_shortcuts_label.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final term in paymentShortcutTerms)
              ActionChip(label: Text(_shortcutLabel(term)), onPressed: widget.isBusy ? null : () => _useShortcut(term)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _note,
          maxLength: maxPaymentNoteLength,
          minLines: 1,
          maxLines: 3,
          decoration: AppInputDecoration.standard(
            isCourtesy ? LocaleKeys.admin_billing_manage_courtesy_note.tr() : LocaleKeys.admin_billing_manage_payment_note.tr(),
          ).copyWith(
            hintText: isCourtesy ? LocaleKeys.admin_billing_manage_courtesy_note_placeholder.tr() : LocaleKeys.admin_billing_manage_payment_note_placeholder.tr(),
            errorText: _showErrors ? _noteError : null,
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (_untilError == null) ...[const SizedBox(height: AppSpacing.xs), _preview(palette)],
        const SizedBox(height: AppSpacing.md),
        FilledButton(onPressed: widget.isBusy ? null : _submit, child: Text(LocaleKeys.admin_billing_manage_apply_plan.tr(namedArgs: {'plan': planName}))),
      ],
    );
  }

  Widget _errorText(String text, AppPalette palette) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: Text(text, style: AppTextStyles.caption.copyWith(color: palette.liveInk)),
  );

  Widget _preview(AppPalette palette) {
    final namedArgs = {
      'date': formatLocalDate(_until, widget.locale),
      'when': describeRelativeDays(countDaysBetween(widget.today, _until)),
      'grace': describeDuration(widget.graceDays, DurationUnit.day),
    };
    final key = widget.graceDays > 0 ? LocaleKeys.admin_billing_manage_preview_grace : LocaleKeys.admin_billing_manage_preview;
    return Text(key.tr(namedArgs: namedArgs), style: AppTextStyles.caption.copyWith(color: palette.ink3));
  }
}
