import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// Un destino de [AppBottomBar]: su nombre y su icono (uno distinto cuando está elegido).
class AppBottomBarItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const AppBottomBarItem({required this.label, required this.icon, required this.selectedIcon});
}

/// La barra inferior de la app: sobre la superficie, con una línea fina arriba; el destino elegido lleva su icono dentro de
/// una píldora de acción suave y su nombre en el texto principal. Solo dibuja y avisa: quien la usa cambia de pantalla.
class AppBottomBar extends StatelessWidget {
  static const double _pillWidth = 58;
  static const double _pillHeight = 32;
  static const double _iconSize = 24;

  final List<AppBottomBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const AppBottomBar({super.key, required this.items, required this.selectedIndex, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.tight, AppSpacing.sm, AppSpacing.tight, AppSpacing.sm),
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _Destination(
                    item: items[index],
                    isSelected: index == selectedIndex,
                    onTap: () => onSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  final AppBottomBarItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _Destination({required this.item, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: isSelected ? null : onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: AppBottomBar._pillWidth,
                  height: AppBottomBar._pillHeight,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? palette.actionSoft : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppBottomBar._pillHeight / 2),
                  ),
                  child: Icon(
                    isSelected ? item.selectedIcon : item.icon,
                    size: AppBottomBar._iconSize,
                    color: isSelected ? palette.actionInk : palette.ink3,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.footnote.copyWith(color: isSelected ? palette.ink : palette.ink3, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
