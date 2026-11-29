import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// Una opción de [ScopeSegmented]: lo que se elige y cómo se llama.
class ScopeOption<T> {
  final T value;
  final String label;

  const ScopeOption({required this.value, required this.label});
}

/// El selector de dos o tres opciones iguales («Mi equipo / Todos»): sobre un fondo hundido, la elegida se levanta en una
/// pastilla de la superficie con una sombra suave.
class ScopeSegmented<T> extends StatelessWidget {
  static const double _innerPadding = 3;

  final List<ScopeOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  const ScopeSegmented({super.key, required this.options, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(_innerPadding),
      decoration: BoxDecoration(color: palette.sunken, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: _Segment(
                label: option.label,
                isSelected: option.value == selected,
                onTap: () => onChanged(option.value),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  static const double _innerRadius = 11;

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _Segment({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isSelected ? null : onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: AppSizes.segmentedControl,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              color: isSelected ? palette.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(_innerRadius),
              boxShadow: isSelected ? palette.shadowSmall : const [],
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.secondary.copyWith(
                color: isSelected ? palette.ink : palette.ink2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
