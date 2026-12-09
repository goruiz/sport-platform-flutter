import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_browse_rules.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_place.dart';

/// El botón «Atrás» (un paso hacia afuera) y las migas («Todos los complejos › Liga Norte › Complejo Sur»): tocar una miga
/// vuelve a ese paso. No se dibuja en la raíz, donde no hay a dónde volver.
class ComplexBrowseTrail extends StatelessWidget {
  final List<ComplexBrowseStep> steps;
  final ValueChanged<ComplexBrowseSelection> onStepSelected;

  const ComplexBrowseTrail({super.key, required this.steps, required this.onStepSelected});

  @override
  Widget build(BuildContext context) {
    final previous = previousStepOf(steps);
    if (previous == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: () => onStepSelected(previous),
            icon: const Icon(Icons.arrow_back),
            label: Text(LocaleKeys.admin_common_back.tr()),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [for (var index = 0; index < steps.length; index++) ..._buildCrumb(context, index)]),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCrumb(BuildContext context, int index) {
    final palette = context.palette;
    final step = steps[index];
    final label = Text(
      step.label,
      style: AppTextStyles.caption.copyWith(color: step.isCurrent ? palette.ink : palette.actionInk, fontWeight: step.isCurrent ? FontWeight.w700 : FontWeight.w500),
    );
    return [
      if (index > 0) Icon(Icons.chevron_right, size: 16, color: palette.ink3),
      step.isCurrent
          ? Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs), child: label)
          : InkWell(
              onTap: () => onStepSelected(step.selection),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs), child: Center(child: label)),
              ),
            ),
    ];
  }
}
