import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_list_rules.dart';
import 'package:sport_platform/modules/admin/billing/presentation/billing_wording.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/expiry_label.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Una organización con su plan: el nombre, el plan y su estado, hasta cuándo lo tiene, su último pago y «Gestionar».
class SubscriptionTile extends StatelessWidget {
  final SubscriptionRow row;
  final String locale;
  final VoidCallback onManage;

  const SubscriptionTile({super.key, required this.row, required this.locale, required this.onManage});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final subscription = row.subscription;
    final lastPaidAt = subscription.lastPaidAt;
    return AppCard(
      onTap: onManage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subscription.organizationName, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              StatusPill(label: subscription.plan.translationKey.tr(), tone: subscription.plan.tone),
              StatusPill(label: subscription.state.translationKey.tr(), tone: subscription.state.tone),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(LocaleKeys.admin_billing_subscriptions_covered_until.tr(), style: AppTextStyles.overline.copyWith(color: palette.ink3)),
          ExpiryLabel(expiry: row.expiry, locale: locale),
          if (lastPaidAt != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${LocaleKeys.admin_billing_subscriptions_last_payment.tr()}: ${formatDateTime(lastPaidAt, locale)}',
              style: AppTextStyles.caption.copyWith(color: palette.ink3),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(onPressed: onManage, icon: const Icon(Icons.tune), label: Text(LocaleKeys.admin_billing_subscriptions_manage.tr())),
          ),
        ],
      ),
    );
  }
}
