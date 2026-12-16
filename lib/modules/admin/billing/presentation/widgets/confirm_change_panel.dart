import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/billing/presentation/billing_wording.dart';

/// El «¿Estás seguro?» de un cambio de planes o pagos, dentro de la misma hoja (sin diálogos apilados): qué va a pasar, lo
/// que significa y dos botones, «Cancelar» y uno que dice lo que hará. Lo más difícil de deshacer va en rojo.
class ConfirmChangePanel extends StatelessWidget {
  final BillingConfirmation confirmation;
  final bool isBusy;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const ConfirmChangePanel({super.key, required this.confirmation, required this.isBusy, required this.onConfirm, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tone = confirmation.isDanger ? StatusTone.live : StatusTone.warn;
    final detail = confirmation.detail;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(color: palette.softOf(tone), borderRadius: BorderRadius.circular(AppRadius.compact)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(confirmation.message, style: AppTextStyles.cardTitle.copyWith(color: palette.inkOf(tone))),
            if (detail != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(detail, style: AppTextStyles.secondary.copyWith(color: palette.inkOf(tone))),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: isBusy ? null : onCancel, child: Text(LocaleKeys.admin_common_cancel.tr()))),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: isBusy ? null : onConfirm,
                    style: confirmation.isDanger ? FilledButton.styleFrom(backgroundColor: palette.fillOf(tone), foregroundColor: palette.onFill) : null,
                    child: Text(isBusy ? LocaleKeys.admin_common_saving.tr() : confirmation.confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
