import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';
import 'package:sport_platform/shared/widgets/tap_area.dart';

/// Una opción de la hoja de un filtro. [value] null es «todos» (sin condición).
class AuditFilterOption<T> {
  final T? value;
  final String label;

  const AuditFilterOption({required this.value, required this.label});
}

/// La ficha de un filtro de la auditoría: dice el nombre del filtro y, cuando está puesto, su valor teñido de verde con una
/// «x» para quitarlo. Tocarla abre la hoja (o el calendario) para elegir.
class AuditFilterChip extends StatelessWidget {
  static const double _iconSize = 16;

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  /// Quita este filtro; solo se ofrece mientras está puesto.
  final VoidCallback? onClear;
  final IconData? icon;

  const AuditFilterChip({super.key, required this.label, required this.isActive, required this.onTap, this.onClear, this.icon});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textColor = isActive ? palette.actionInk : palette.ink2;
    final chip = Material(
      color: isActive ? palette.actionSoft : palette.surface,
      shape: StadiumBorder(side: BorderSide(color: isActive ? palette.action : palette.line2)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: AppSizes.chip,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.control),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: _iconSize, color: textColor), const SizedBox(width: AppSpacing.tight)],
              Text(
                label,
                style: AppTextStyles.secondary.copyWith(color: textColor, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: AppSpacing.xs),
              if (isActive && onClear != null)
                GestureDetector(
                  onTap: onClear,
                  child: Icon(Icons.close, size: _iconSize, color: textColor),
                )
              else
                Icon(Icons.keyboard_arrow_down, size: _iconSize, color: palette.ink3),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: ExcludeSemantics(
        child: TapArea(onTap: onTap, child: chip),
      ),
    );
  }
}

/// Abre una hoja con las opciones de un filtro; la elegida lleva una marca. Elegir una la aplica y cierra la hoja.
Future<void> showAuditOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<AuditFilterOption<T>> options,
  required T? selected,
  required ValueChanged<T?> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.snug, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.lg, AppSpacing.xs, AppSpacing.md),
              child: Text(title, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink)),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: options.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (_, index) => _OptionRow(
                  option: options[index],
                  isCurrent: options[index].value == selected,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onSelected(options[index].value);
                  },
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _OptionRow<T> extends StatelessWidget {
  final AuditFilterOption<T> option;
  final bool isCurrent;
  final VoidCallback onTap;

  const _OptionRow({required this.option, required this.isCurrent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: isCurrent ? palette.actionSoft : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.option),
        side: BorderSide(color: isCurrent ? palette.action : palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Text(option.label, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                ),
                if (isCurrent) Icon(Icons.check_circle, color: palette.actionInk),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
