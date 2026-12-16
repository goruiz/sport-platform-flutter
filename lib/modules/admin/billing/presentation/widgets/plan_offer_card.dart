import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/money_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_capability.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_feature.dart';
import 'package:sport_platform/modules/admin/billing/presentation/billing_wording.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Un plan en oferta: su nombre y precio, los precios por plazo, cada límite y lo que incluye. [isCurrent] marca el plan que
/// tiene quien mira y [onEdit] (solo el propietario) abre su edición.
class PlanOfferCard extends StatelessWidget {
  final PlanOfferModel offer;
  final String locale;
  final bool isCurrent;
  final VoidCallback? onEdit;

  const PlanOfferCard({super.key, required this.offer, required this.locale, this.isCurrent = false, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final price = offer.price;
    final description = offer.description;
    return AppCard(
      accent: isCurrent ? palette.action : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(describePlanName(offer), style: AppTextStyles.cardTitle.copyWith(color: palette.ink))),
              if (isCurrent) StatusPill(label: LocaleKeys.admin_billing_plans_current.tr(), tone: offer.plan.tone),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            price == null
                ? LocaleKeys.admin_billing_plans_free_price.tr()
                : '${formatMoney(price.amountCents, price.currency, locale)} ${LocaleKeys.admin_billing_plans_per_period.tr(namedArgs: {'period': describeDuration(price.periodDays, DurationUnit.day)})}',
            style: AppTextStyles.sectionTitle.copyWith(color: palette.ink),
          ),
          if (description != null && description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(description, style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
          ],
          if (price != null && price.termPrices.isNotEmpty) ..._terms(palette),
          ..._limits(palette),
          ..._capabilities(palette),
          if (onEdit != null) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit_outlined), label: Text(LocaleKeys.admin_billing_plans_edit.tr())),
          ],
        ],
      ),
    );
  }

  List<Widget> _terms(AppPalette palette) => [
    _sectionTitle(LocaleKeys.admin_billing_plans_section_terms.tr(), palette),
    for (final line in describeTerms(offer.price!, locale)) Text(line, style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
  ];

  List<Widget> _limits(AppPalette palette) => [
    _sectionTitle(LocaleKeys.admin_billing_plans_section_limits.tr(), palette),
    for (final feature in PlanFeature.values)
      _line(label: feature.translationKey.tr(), value: describeLimit(offer.limitOf(feature)), palette: palette),
  ];

  List<Widget> _capabilities(AppPalette palette) => [
    _sectionTitle(LocaleKeys.admin_billing_plans_section_includes.tr(), palette),
    for (final capability in PlanCapability.values)
      _line(
        label: capability.translationKey.tr(),
        value: offer.capabilities.contains(capability) ? LocaleKeys.admin_billing_plans_included.tr() : LocaleKeys.admin_billing_plans_not_included.tr(),
        palette: palette,
      ),
  ];

  Widget _sectionTitle(String text, AppPalette palette) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
    child: Text(text, style: AppTextStyles.overline.copyWith(color: palette.ink3)),
  );

  Widget _line({required String label, required String value, required AppPalette palette}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.hairline),
    child: Row(
      children: [
        Expanded(child: Text(label, style: AppTextStyles.secondary.copyWith(color: palette.ink2))),
        Text(value, style: AppTextStyles.secondary.copyWith(color: palette.ink, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
