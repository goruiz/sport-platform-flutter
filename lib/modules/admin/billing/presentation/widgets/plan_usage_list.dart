import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_usage_rules.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/progress_bar.dart';

/// «Uso de tu plan»: cada límite con lo que la organización usa de él, una barra de avance y cuántos elementos quedaron
/// bloqueados por pasarse. Lo bloqueado se dice con palabras, no solo con color.
class PlanUsageList extends StatelessWidget {
  final List<PlanUsageLine> lines;

  const PlanUsageList({super.key, required this.lines});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.admin_billing_usage_title.tr(), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
          const SizedBox(height: AppSpacing.xs),
          Text(LocaleKeys.admin_billing_usage_hint.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
          for (final line in lines) ...[const SizedBox(height: AppSpacing.md), _buildLine(line, palette)],
        ],
      ),
    );
  }

  Widget _buildLine(PlanUsageLine line, AppPalette palette) {
    final fraction = line.usedFraction;
    final amount = line.limit == null
        ? LocaleKeys.admin_billing_usage_unlimited.tr(namedArgs: {'used': '${line.used}'})
        : LocaleKeys.admin_billing_usage_used_of.tr(namedArgs: {'used': '${line.used}', 'limit': '${line.limit}'});
    final status = line.hasLockedItems
        ? LocaleKeys.admin_billing_usage_locked.tr(namedArgs: {'count': '${line.lockedCount}'})
        : LocaleKeys.admin_billing_usage_within_plan.tr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(line.feature.translationKey.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2))),
            Text(amount, style: AppTextStyles.secondary.copyWith(color: palette.ink, fontWeight: FontWeight.w600)),
          ],
        ),
        if (fraction != null) ...[
          const SizedBox(height: AppSpacing.tight),
          ProgressBar(value: fraction, semanticLabel: line.feature.translationKey.tr()),
        ],
        const SizedBox(height: AppSpacing.xs),
        Text(status, style: AppTextStyles.caption.copyWith(color: line.hasLockedItems ? palette.liveInk : palette.ink3)),
      ],
    );
  }
}
