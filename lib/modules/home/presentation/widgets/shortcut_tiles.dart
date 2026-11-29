import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// Lo que se ve de un atajo, ya con su nombre, su icono y lo que hace al tocarlo (el Inicio lo arma a partir de un
/// `HomeShortcut`). Lo comparten los cuadritos y la hoja «Más».
class HomeShortcutView {
  final String label;
  final IconData icon;
  final String? description;

  /// Cuántas cosas esperan (las invitaciones pendientes); 0 no dibuja contador.
  final int badgeCount;
  final VoidCallback onTap;

  const HomeShortcutView({required this.label, required this.icon, this.description, this.badgeCount = 0, required this.onTap});
}

/// La fila de atajos del Inicio: cuadritos de un solo tono (un icono sobre fondo hundido y su nombre debajo).
class ShortcutTiles extends StatelessWidget {
  final List<HomeShortcutView> tiles;

  const ShortcutTiles({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < tiles.length; index++) ...[
            if (index > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(child: _Tile(view: tiles[index])),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  static const double _minHeight = 92;
  static const double _iconTile = 42;
  static const double _iconTileRadius = 14;
  static const double _iconSize = 22;

  final HomeShortcutView view;

  const _Tile({required this.view});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(AppRadius.row);
    return Semantics(
      button: true,
      label: view.badgeCount > 0 ? '${view.label}: ${view.badgeCount}' : view.label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(color: palette.surface, borderRadius: radius, border: Border.all(color: palette.line)),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: view.onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _minHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.md, AppSpacing.xs, AppSpacing.snug),
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: _iconTile,
                            height: _iconTile,
                            decoration: BoxDecoration(color: palette.sunken, borderRadius: BorderRadius.circular(_iconTileRadius)),
                            child: Icon(view.icon, size: _iconSize, color: palette.ink),
                          ),
                          if (view.badgeCount > 0)
                            Positioned(
                              top: -AppSpacing.tight,
                              right: -AppSpacing.snug,
                              child: Container(
                                constraints: const BoxConstraints(minWidth: AppSizes.countBadge, minHeight: AppSizes.countBadge),
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: palette.live,
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                  border: Border.all(color: palette.surface, width: 2),
                                ),
                                child: Text('${view.badgeCount}', style: AppTextStyles.micro.copyWith(color: palette.onFill)),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        view.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.footnote.copyWith(color: palette.ink2, fontWeight: FontWeight.w600, height: 1.2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
