import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/modules/admin/billing/data/models/payment_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/money_rules.dart';
import 'package:de_rebote/modules/admin/billing/presentation/billing_wording.dart';
import 'package:de_rebote/shared/widgets/app_card.dart';

/// Un pago: el monto, el plan que compró y cuándo. El propietario además ve de qué organización es ([showOrganization]).
/// Cómo se pagó y la nota ([showsHowItWasPaid]) no se le muestran a quien contrata: hablan de pagos hechos por fuera de
/// la app y Google Play no lo permite.
class PaymentTile extends StatelessWidget {
  final PaymentModel payment;
  final String locale;
  final bool showOrganization;
  final bool showsHowItWasPaid;

  const PaymentTile({super.key, required this.payment, required this.locale, this.showOrganization = false, this.showsHowItWasPaid = true});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final organizationName = payment.organizationName;
    final plan = payment.plan;
    final note = showsHowItWasPaid ? payment.note : null;
    final details = [
      if (plan != null) plan.translationKey.tr(),
      if (showsHowItWasPaid) describeProvider(payment),
      describeDuration(payment.periodDays, DurationUnit.day),
      formatDateTime(payment.paidAt ?? payment.createdAt, locale),
    ];
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  showOrganization && organizationName != null ? organizationName : formatMoney(payment.amountCents, payment.currency, locale),
                  style: AppTextStyles.cardTitle.copyWith(color: palette.ink),
                ),
              ),
              if (showOrganization) Text(formatMoney(payment.amountCents, payment.currency, locale), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(details.join(' · '), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(note, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
          ],
        ],
      ),
    );
  }
}
