import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/tap_area.dart';

/// Una ficha de [FilterChips]: lo que filtra, cómo se llama y, si se sabe, cuántos resultados da.
class FilterChipItem<T> {
  final T value;
  final String label;
  final int? count;

  const FilterChipItem({required this.value, required this.label, this.count});

  /// Una ficha sin resultados y que no es la elegida no sirve para nada: se deshabilita.
  bool isEnabled({required bool isSelected}) => isSelected || (count ?? 1) > 0;
}

/// La fila de fichas de filtro (Próximos · Resultados · Todos), con el número de resultados de cada una. La elegida se
/// tiñe de verde suave con su borde; una sin resultados queda deshabilitada. Se desplaza hacia un lado si no caben.
class FilterChips<T> extends StatelessWidget {
  final List<FilterChipItem<T>> items;
  final T selected;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  const FilterChips({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.page),
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0) const SizedBox(width: AppSpacing.sm),
            _Chip(
              item: items[index],
              isSelected: items[index].value == selected,
              onTap: () => onSelected(items[index].value),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip<T> extends StatelessWidget {
  static const double _disabledOpacity = 0.45;
  static const double _countOpacity = 0.8;

  final FilterChipItem<T> item;
  final bool isSelected;
  final VoidCallback onTap;

  const _Chip({required this.item, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEnabled = item.isEnabled(isSelected: isSelected);
    final textColor = isSelected ? palette.actionInk : palette.ink2;
    final count = item.count;
    final chip = Material(
      color: isSelected ? palette.actionSoft : palette.surface,
      shape: StadiumBorder(side: BorderSide(color: isSelected ? palette.action : palette.line2)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: isEnabled ? onTap : null,
        child: Container(
          height: AppSizes.chip,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.control),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.label, style: AppTextStyles.secondary.copyWith(color: textColor, fontWeight: FontWeight.w600)),
              if (count != null) ...[
                const SizedBox(width: AppSpacing.tight),
                Text(
                  '$count',
                  style: AppTextStyles.secondary.copyWith(
                    color: textColor.withValues(alpha: _countOpacity),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: isEnabled,
      selected: isSelected,
      label: count == null ? item.label : '${item.label} $count',
      child: ExcludeSemantics(
        child: Opacity(
          opacity: isEnabled ? 1 : _disabledOpacity,
          child: TapArea(onTap: isEnabled ? onTap : null, child: chip),
        ),
      ),
    );
  }
}
