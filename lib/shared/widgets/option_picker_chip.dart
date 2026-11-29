import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';
import 'package:sport_platform/shared/widgets/tap_area.dart';

/// Una opción de [OptionPickerChip]: lo que se elige y cómo se llama.
class PickerOption {
  final String id;
  final String label;

  const PickerOption({required this.id, required this.label});
}

/// El chip de la opción elegida (con un icono y una flecha) que, al tocarlo, abre una hoja para elegir otra. Lo usan las
/// pantallas que muestran lo de un solo torneo a la vez (Partidos en «Todos», Complejos y canchas).
class OptionPickerChip extends StatelessWidget {
  static const double _iconSize = 16;

  final List<PickerOption> options;
  final String? selectedId;
  final String sheetTitle;
  final IconData icon;
  final ValueChanged<String> onSelected;

  const OptionPickerChip({
    super.key,
    required this.options,
    required this.selectedId,
    required this.sheetTitle,
    this.icon = Icons.emoji_events_outlined,
    required this.onSelected,
  });

  PickerOption? get _selected {
    for (final option in options) {
      if (option.id == selectedId) return option;
    }
    return options.isEmpty ? null : options.first;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    if (selected == null) return const SizedBox.shrink();
    final palette = context.palette;
    Future<void> open() => _openSheet(context, selected);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          button: true,
          label: '$sheetTitle: ${selected.label}',
          child: ExcludeSemantics(
            child: TapArea(
              onTap: open,
              child: Material(
                color: palette.surface,
                shape: StadiumBorder(side: BorderSide(color: palette.line2)),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: open,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppSizes.chip),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.control),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: _iconSize, color: palette.ink2),
                        const SizedBox(width: AppSpacing.tight),
                        Flexible(
                          child: Text(
                            selected.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.secondary.copyWith(color: palette.ink, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Icon(Icons.keyboard_arrow_down, size: _iconSize, color: palette.ink3),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context, PickerOption current) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final palette = sheetContext.palette;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.snug, AppSpacing.lg, AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHandle(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.lg, AppSpacing.xs, AppSpacing.md),
                  child: Text(sheetTitle, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: 21)),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: options.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final option = options[index];
                      final isCurrent = option.id == current.id;
                      return Material(
                        color: isCurrent ? palette.actionSoft : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.option),
                          side: BorderSide(color: isCurrent ? palette.action : palette.line),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                            onSelected(option.id);
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                children: [
                                  Expanded(child: Text(option.label, style: AppTextStyles.cardTitle.copyWith(color: palette.ink))),
                                  if (isCurrent) Icon(Icons.check_circle, color: palette.actionInk),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
