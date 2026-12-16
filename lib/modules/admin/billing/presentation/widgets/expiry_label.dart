import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_expiry_rules.dart';
import 'package:sport_platform/modules/admin/billing/presentation/billing_wording.dart';

/// Hasta cuándo tiene su plan una organización: la frase («Vence dentro de 5 días») con el color de su urgencia y, debajo, el
/// último día. El color nunca va solo: la urgencia siempre está en las palabras.
class ExpiryLabel extends StatelessWidget {
  final SubscriptionExpiryView expiry;
  final String locale;

  const ExpiryLabel({super.key, required this.expiry, required this.locale});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final lastDay = expiry.lastDay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(describeExpiry(expiry), style: AppTextStyles.secondary.copyWith(color: palette.inkOf(expiry.kind.tone), fontWeight: FontWeight.w600)),
        if (lastDay != null && expiryHasDate(expiry)) Text(formatLocalDate(lastDay, locale), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
      ],
    );
  }
}
