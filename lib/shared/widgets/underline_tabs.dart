import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// Las pestañas de una pantalla (Resumen · Partidos · Posiciones · Líderes): la elegida lleva una raya verde debajo y el
/// texto principal; las demás, el texto terciario. Solo dibuja y avisa: quien la usa muestra el contenido de la elegida.
/// Se desplaza hacia un lado si no caben.
class UnderlineTabs extends StatelessWidget {
  static const double _underlineThickness = 3;

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final EdgeInsetsGeometry padding;

  const UnderlineTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.page),
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.bg,
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          children: [
            for (var index = 0; index < labels.length; index++)
              _Tab(
                label: labels[index],
                isSelected: index == selectedIndex,
                thickness: _underlineThickness,
                onTap: () => onChanged(index),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final double thickness;
  final VoidCallback onTap;

  const _Tab({required this.label, required this.isSelected, required this.thickness, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: isSelected ? null : onTap,
          child: Container(
            height: AppSizes.touchTarget,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: isSelected ? palette.action : Colors.transparent, width: thickness)),
            ),
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                color: isSelected ? palette.ink : palette.ink3,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
