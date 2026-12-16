import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/users/domain/user_organization_browse.dart';

/// El camino de la pantalla de usuarios: el botón «Atrás» y las migas «Todas las organizaciones › Liga Norte», donde tocar la
/// primera vuelve a las tarjetas. El último eslabón es donde se está.
class UserBrowseBar extends StatelessWidget {
  final List<UserBrowseStep> steps;
  final VoidCallback onBack;
  final ValueChanged<UserOrganizationSelection?> onStepTap;

  const UserBrowseBar({super.key, required this.steps, required this.onBack, required this.onStepTap});

  @override
  Widget build(BuildContext context) {
    final previousLabel = steps.length > 1 ? steps[steps.length - 2].label : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          IconButton(
            tooltip: previousLabel == null
                ? LocaleKeys.admin_common_back.tr()
                : LocaleKeys.admin_users_browse_back_to.tr(namedArgs: {'name': previousLabel}),
            onPressed: steps.length > 1 ? onBack : null,
            icon: const Icon(Icons.arrow_back),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [for (var index = 0; index < steps.length; index++) _Crumb(step: steps[index], isFirst: index == 0, onTap: onStepTap)]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Crumb extends StatelessWidget {
  final UserBrowseStep step;
  final bool isFirst;
  final ValueChanged<UserOrganizationSelection?> onTap;

  const _Crumb({required this.step, required this.isFirst, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = Text(
      step.label,
      style: AppTextStyles.secondary.copyWith(
        color: step.isCurrent ? palette.ink : palette.actionInk,
        fontWeight: step.isCurrent ? FontWeight.w700 : FontWeight.w600,
      ),
    );
    return Row(
      children: [
        if (!isFirst) Icon(Icons.chevron_right, size: 18, color: palette.ink3),
        step.isCurrent
            ? label
            : InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () => onTap(step.selection),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs), child: Center(child: label)),
                ),
              ),
      ],
    );
  }
}
