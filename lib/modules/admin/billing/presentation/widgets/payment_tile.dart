import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/data/models/payment_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/money_rules.dart';
import 'package:sport_platform/modules/admin/billing/presentation/billing_wording.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// Un pago: el monto, el plan que compró, cómo se pagó, cuándo y, si la hay, la nota con que se registró. El propietario
/// además ve de qué organización es ([showOrganization]).
class PaymentTile extends StatelessWidget {
  final PaymentModel payment;
  final String locale;
  final bool showOrganization;

  const PaymentTile({super.key, required this.payment, required this.locale, this.showOrganization = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final organizationName = payment.organizationName;
    final plan = payment.plan;
    final note = payment.note;
    final details = [
      if (plan != null) plan.translationKey.tr(),
      describeProvider(payment),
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
