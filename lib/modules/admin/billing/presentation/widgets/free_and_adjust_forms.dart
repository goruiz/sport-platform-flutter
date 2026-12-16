import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/domain/billing_error_code.dart';
import 'package:sport_platform/modules/admin/billing/domain/billing_requests.dart';

/// Pasar a una organización al plan Gratis a mano. Pide una nota con el motivo y entrega el cambio ([onSubmit]); quien lo abrió
/// pide la confirmación.
class FreeSwitchForm extends StatefulWidget {
  final bool isBusy;
  final ValueChanged<PendingBillingChange> onSubmit;

  const FreeSwitchForm({super.key, required this.isBusy, required this.onSubmit});

  @override
  State<FreeSwitchForm> createState() => _FreeSwitchFormState();
}

class _FreeSwitchFormState extends State<FreeSwitchForm> {
  final _note = TextEditingController();
  bool _showErrors = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _showErrors = true);
    final note = _note.text.trim();
    if (note.isNotEmpty) widget.onSubmit(SwitchToFreeChange(note));
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.admin_billing_manage_free_hint.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _note,
          maxLength: maxPaymentNoteLength,
          minLines: 1,
          maxLines: 3,
          decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_manage_note.tr()).copyWith(
            hintText: LocaleKeys.admin_billing_manage_note_placeholder.tr(),
            errorText: _showErrors && _note.text.trim().isEmpty ? BillingErrorCode.noteRequired.translationKey.tr() : null,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton(onPressed: widget.isBusy ? null : _submit, child: Text(LocaleKeys.admin_billing_manage_apply_free.tr())),
      ],
    );
  }
}

/// La corrección de días, solo para un error de fecha: suma (positivo) o quita (negativo) días de cobertura, con una nota
/// obligatoria. Va plegada, porque la vía normal es activar el plan con su fecha.
class CoverageAdjustForm extends StatefulWidget {
  final bool isBusy;
  final ValueChanged<PendingBillingChange> onSubmit;

  const CoverageAdjustForm({super.key, required this.isBusy, required this.onSubmit});

  @override
  State<CoverageAdjustForm> createState() => _CoverageAdjustFormState();
}

class _CoverageAdjustFormState extends State<CoverageAdjustForm> {
  final _days = TextEditingController();
  final _note = TextEditingController();
  bool _showErrors = false;

  @override
  void dispose() {
    _days.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _parsedDays => int.tryParse(_days.text.trim());

  String? get _daysError {
    final days = _parsedDays;
    return days == null || days == 0 || days.abs() > maxAdjustmentDays ? BillingErrorCode.daysOutOfRange.translationKey.tr() : null;
  }

  String? get _noteError => _note.text.trim().isEmpty ? BillingErrorCode.noteRequired.translationKey.tr() : null;

  void _submit() {
    setState(() => _showErrors = true);
    if (_daysError != null || _noteError != null) return;
    widget.onSubmit(AdjustCoverageChange(CoverageAdjustmentRequest(days: _parsedDays!, note: _note.text.trim())));
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: palette.line),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.md),
        title: Text(LocaleKeys.admin_billing_manage_adjust_title.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
        children: [
          Text(
            LocaleKeys.admin_billing_manage_adjust_hint.tr(namedArgs: {'max': '$maxAdjustmentDays'}),
            style: AppTextStyles.caption.copyWith(color: palette.ink3),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _days,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^-?\d*'))],
            decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_manage_days.tr()).copyWith(errorText: _showErrors ? _daysError : null),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _note,
            maxLength: maxPaymentNoteLength,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_billing_manage_note.tr()).copyWith(
              hintText: LocaleKeys.admin_billing_manage_note_placeholder.tr(),
              errorText: _showErrors ? _noteError : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(onPressed: widget.isBusy ? null : _submit, child: Text(LocaleKeys.admin_billing_manage_apply_adjustment.tr())),
          ),
        ],
      ),
    );
  }
}
