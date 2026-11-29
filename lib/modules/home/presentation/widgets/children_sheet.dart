import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/home/presentation/widgets/shortcut_tiles.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';

/// La hoja «Más» del Inicio: todos los atajos en una lista, para los que no caben en la fila.
class ChildrenSheet extends StatelessWidget {
  static const double _iconTile = 40;
  static const double _iconTileRadius = 14;

  final String title;
  final List<HomeShortcutView> shortcuts;

  const ChildrenSheet({super.key, required this.title, required this.shortcuts});

  /// Abre la hoja; al elegir un atajo se cierra y hace lo suyo.
  static Future<void> show(BuildContext context, {required String title, required List<HomeShortcutView> shortcuts}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChildrenSheet(title: title, shortcuts: shortcuts),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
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
              child: Text(title, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: 21)),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: shortcuts.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final shortcut = shortcuts[index];
                  return Material(
                    color: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.option),
                      side: BorderSide(color: palette.line),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        shortcut.onTap();
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Container(
                                width: _iconTile,
                                height: _iconTile,
                                decoration: BoxDecoration(color: palette.sunken, borderRadius: BorderRadius.circular(_iconTileRadius)),
                                child: Icon(shortcut.icon, color: palette.ink, size: 22),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(shortcut.label, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                                    if (shortcut.description != null)
                                      Text(shortcut.description!, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
                                  ],
                                ),
                              ),
                              if (shortcut.badgeCount > 0)
                                Text('${shortcut.badgeCount}', style: AppTextStyles.cardTitle.copyWith(color: palette.liveInk)),
                              Icon(Icons.chevron_right, color: palette.ink3),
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
  }
}
