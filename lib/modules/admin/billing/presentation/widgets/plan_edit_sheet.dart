import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_input_decoration.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/core/utils/app_logger.dart';
import 'package:de_rebote/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_error_code.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_requests.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_term.dart';
import 'package:de_rebote/modules/admin/billing/domain/money_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_capability.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_edit_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_feature.dart';
import 'package:de_rebote/modules/admin/billing/domain/term_price_rules.dart';
import 'package:de_rebote/modules/admin/billing/presentation/billing_wording.dart';
import 'package:de_rebote/modules/admin/billing/presentation/widgets/confirm_change_panel.dart';
import 'package:de_rebote/modules/admin/shared/data/admin_failure.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:de_rebote/shared/widgets/sheet_handle.dart';

/// La edición de un plan (solo el propietario): los textos que se muestran, el precio y los precios por plazo (solo en un plan
/// con precio de lista), los límites que se marcan de una lista y lo que incluye. Lo que se guarda rige para todas las
/// organizaciones, así que antes de enviar pregunta «¿Estás seguro?» dentro de la misma hoja. Se cierra con true al guardar.
class PlanEditSheet extends StatefulWidget {
  final PlanOfferModel offer;
  final String locale;
  final Future<void> Function(PlanUpdateRequest request) onSave;

  const PlanEditSheet({super.key, required this.offer, required this.locale, required this.onSave});

  static Future<bool> show(BuildContext context, {required PlanOfferModel offer, required String locale, required Future<void> Function(PlanUpdateRequest request) onSave}) async {
    final saved = await showAdminFormSheet<bool>(context, builder: (_) => PlanEditSheet(offer: offer, locale: locale, onSave: onSave));
    return saved == true;
  }

  @override
  State<PlanEditSheet> createState() => _PlanEditSheetState();
}

class _PlanEditSheetState extends State<PlanEditSheet> {
  late final PlanEditDraft _initial = buildPlanEditDraft(widget.offer);
  late final _name = TextEditingController(text: _initial.name);
  late final _description = TextEditingController(text: _initial.description);
  late final _price = TextEditingController(text: _initial.price?.toStringAsFixed(2) ?? '');
  late final _currency = TextEditingController(text: _initial.currency);
  late final _period = TextEditingController(text: '${_initial.periodDays ?? defaultPlanPeriodDays}');
  late final Map<BillingTerm, TextEditingController> _termDiscounts = {
    for (final term in BillingTerm.values) term: TextEditingController(text: _initial.termDiscounts[term]?.toString() ?? ''),
  };
  late final Map<PlanFeature, TextEditingController> _limitValues = {
    for (final feature in PlanFeature.values) feature: TextEditingController(text: '${_initial.limits[feature] ?? defaultPlanLimitValue}'),
  };
  late final Set<PlanFeature> _enabledLimits = _initial.limits.keys.toSet();
  late final Set<PlanCapability> _capabilities = {..._initial.capabilities};

  bool _showErrors = false;
  bool _isConfirming = false;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _hasPrice => widget.offer.plan.hasListPrice;

  /// El total de equipos de un plan que no lo fija se escribe al activarlo, así que aquí no tendría efecto.
  late final List<PlanFeature> _editableLimits = [
    for (final feature in PlanFeature.values)
      if (feature != PlanFeature.maxTeams || !widget.offer.plan.needsTeamLimit) feature,
  ];

  @override
  void dispose() {
    for (final controller in [_name, _description, _price, _currency, _period, ..._termDiscounts.values, ..._limitValues.values]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Lo que el formulario tiene escrito. Un valor ilegible queda en null y lo explica la validación.
  PlanEditDraft _readDraft() => PlanEditDraft(
    name: _name.text,
    description: _description.text,
    price: parseAmount(_price.text),
    currency: _currency.text,
    periodDays: int.tryParse(_period.text.trim()),
    termDiscounts: {
      for (final entry in _termDiscounts.entries)
        if (_readPercent(entry.value) != null) entry.key: _readPercent(entry.value)!,
    },
    limits: {
      for (final feature in _enabledLimits)
        if (int.tryParse(_limitValues[feature]!.text.trim()) != null) feature: int.parse(_limitValues[feature]!.text.trim()),
    },
    capabilities: _capabilities,
  );

  String? get _priceError => !_hasPrice || isPlanPriceValid(parseAmount(_price.text)) ? null : BillingErrorCode.priceOutOfRange.translationKey.tr();

  String? get _currencyError => !_hasPrice || isPlanCurrencyValid(_currency.text) ? null : BillingErrorCode.invalidCurrency.translationKey.tr();

  String? get _periodError => !_hasPrice || isPlanPeriodValid(int.tryParse(_period.text.trim())) ? null : BillingErrorCode.periodOutOfRange.translationKey.tr();

  int? _readPercent(TextEditingController controller) => int.tryParse(controller.text.trim());

  String? _termError(BillingTerm term) {
    final controller = _termDiscounts[term]!;
    if (controller.text.trim().isEmpty) return null;
    return isTermDiscountValid(_readPercent(controller)) ? null : BillingErrorCode.discountOutOfRange.translationKey.tr();
  }

  String? _limitError(PlanFeature feature) =>
      !_enabledLimits.contains(feature) || isPlanLimitValid(int.tryParse(_limitValues[feature]!.text.trim()))
          ? null
          : BillingErrorCode.limitOutOfRange.translationKey.tr();

  bool get _isValid =>
      _priceError == null &&
      _currencyError == null &&
      _periodError == null &&
      (!_hasPrice || BillingTerm.values.every((term) => _termError(term) == null)) &&
      _editableLimits.every((feature) => _limitError(feature) == null);

  void _askToConfirm() {
    setState(() {
      _showErrors = true;
      _errorMessage = null;
      _isConfirming = _isValid;
    });
  }

  Future<void> _save() async {
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await widget.onSave(buildPlanUpdateRequest(_readDraft(), widget.offer.plan));
      if (mounted) Navigator.of(context).pop(true);
    } catch (error, stackTrace) {
      AppLogger.error('PlanEditSheet._save', error, stackTrace);
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _isConfirming = false;
        _errorMessage = describeBillingFailure(AdminFailure.of(error), fallbackKey: LocaleKeys.admin_billing_plan_edit_errors_save);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final plan = widget.offer.plan;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.snug, AppSpacing.xl, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              LocaleKeys.admin_billing_plan_edit_title.tr(namedArgs: {'plan': plan.translationKey.tr()}),
              style: AppTextStyles.sectionTitle.copyWith(color: palette.ink),
            ),
          ),
          _section(LocaleKeys.admin_billing_plan_edit_texts_title.tr(), palette, hint: LocaleKeys.admin_billing_plan_edit_texts_hint.tr()),
          _textFields(),
          if (widget.offer.plan.isPaid && !_hasPrice)
            _section(LocaleKeys.admin_billing_plans_price_on_request.tr(), palette, hint: LocaleKeys.admin_billing_plan_edit_quoted_hint.tr()),
          if (_hasPrice) ...[
            _section(LocaleKeys.admin_billing_plan_edit_price_title.tr(), palette),
            _priceFields(),
            _section(LocaleKeys.admin_billing_plan_edit_terms_title.tr(), palette, hint: LocaleKeys.admin_billing_plan_edit_terms_hint.tr(namedArgs: {for (final term in BillingTerm.values) term.name: '${term.defaultDiscountPercent}'})),
            for (final term in BillingTerm.values) _termField(term, palette),
          ],
          _section(LocaleKeys.admin_billing_plan_edit_limits_title.tr(), palette, hint: LocaleKeys.admin_billing_plan_edit_limits_hint.tr()),
          for (final feature in _editableLimits) _limitRow(feature),
          _section(LocaleKeys.admin_billing_plan_edit_capabilities_title.tr(), palette, hint: LocaleKeys.admin_billing_plan_edit_capabilities_hint.tr()),
          for (final capability in PlanCapability.values) _capabilityRow(capability, palette),
          const SizedBox(height: AppSpacing.lg),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(_errorMessage!, style: AppTextStyles.secondary.copyWith(color: palette.liveInk)),
            ),
          if (_isConfirming)
            ConfirmChangePanel(
              confirmation: buildPlanEditConfirmation(plan),
              isBusy: _isSaving,
              onConfirm: _save,
              onCancel: () => setState(() => _isConfirming = false),
            )
          else
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(LocaleKeys.admin_common_cancel.tr()))),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: FilledButton(onPressed: _askToConfirm, child: Text(LocaleKeys.admin_billing_plan_edit_save.tr()))),
              ],
            ),
        ],
      ),
    );
  }

  Widget _section(String title, AppPalette palette, {String? hint}) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
        if (hint != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(hint, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
        ],
      ],
    ),
  );

  Widget _textFields() => Column(
    children: [
      TextField(
        controller: _name,
        maxLength: planNameMaxLength,
        decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_plan_edit_name.tr()),
      ),
      TextField(
        controller: _description,
        maxLength: planDescriptionMaxLength,
        minLines: 1,
        maxLines: 3,
        decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_plan_edit_description.tr()),
      ),
    ],
  );

  Widget _priceFields() => Column(
    children: [
      TextField(
        controller: _price,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_plan_edit_price.tr()).copyWith(errorText: _showErrors ? _priceError : null),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: AppSpacing.md),
      TextField(
        controller: _currency,
        maxLength: 3,
        textCapitalization: TextCapitalization.characters,
        decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_plan_edit_currency.tr()).copyWith(errorText: _showErrors ? _currencyError : null),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: AppSpacing.sm),
      TextField(
        controller: _period,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_plan_edit_period_days.tr()).copyWith(errorText: _showErrors ? _periodError : null),
        onChanged: (_) => setState(() {}),
      ),
    ],
  );

  /// El precio que da el descuento escrito sobre el precio mensual, lo que equivale al mes y el propio descuento.
  String? _termEquivalent(BillingTerm term) {
    final controller = _termDiscounts[term]!;
    final percent = controller.text.trim().isEmpty ? term.defaultDiscountPercent : _readPercent(controller);
    final monthlyPrice = parseAmount(_price.text);
    if (!isTermDiscountValid(percent) || monthlyPrice == null || monthlyPrice <= 0) return null;
    final monthlyCents = toCents(monthlyPrice);
    final termCents = getDiscountedTermCents(monthlyAmountCents: monthlyCents, months: term.months, discountPercent: percent!);
    final typed = _currency.text.trim().toUpperCase();
    final currency = typed.isEmpty ? defaultPlanCurrency : typed;
    final values = {
      'price': formatMoney(termCents, currency, widget.locale),
      'monthly': formatMoney(getTermMonthlyEquivalentCents(termCents, term.months), currency, widget.locale),
    };
    return LocaleKeys.admin_billing_plan_edit_term_equivalent.tr(namedArgs: {...values, 'percent': '$percent'});
  }

  Widget _termField(BillingTerm term, AppPalette palette) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: TextField(
      controller: _termDiscounts[term],
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: AppInputDecoration.standard(
        LocaleKeys.admin_billing_plan_edit_term_discount.tr(namedArgs: {'term': term.translationKey.tr(), 'duration': describeDuration(term.months, DurationUnit.month)}),
      ).copyWith(hintText: '${term.defaultDiscountPercent}', helperText: _termEquivalent(term), helperMaxLines: 2, errorText: _showErrors ? _termError(term) : null),
      onChanged: (_) => setState(() {}),
    ),
  );

  Widget _limitRow(PlanFeature feature) {
    final isEnabled = _enabledLimits.contains(feature);
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(feature.translationKey.tr()),
          value: isEnabled,
          onChanged: (value) => setState(() => value ? _enabledLimits.add(feature) : _enabledLimits.remove(feature)),
        ),
        if (isEnabled)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: TextField(
              controller: _limitValues[feature],
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_plan_edit_limit_value.tr()).copyWith(errorText: _showErrors ? _limitError(feature) : null),
              onChanged: (_) => setState(() {}),
            ),
          ),
      ],
    );
  }

  Widget _capabilityRow(PlanCapability capability, AppPalette palette) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    title: Text(capability.translationKey.tr()),
    subtitle: Text(capability.hintTranslationKey.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
    value: _capabilities.contains(capability),
    onChanged: (value) => setState(() => value == true ? _capabilities.add(capability) : _capabilities.remove(capability)),
  );
}
