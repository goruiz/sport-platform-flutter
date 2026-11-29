import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';

/// Un equipo del selector: lo justo para dibujar su ficha.
class TeamSelectorItem {
  final String teamId;
  final String name;
  final String? logoUrl;
  final bool isCaptain;

  const TeamSelectorItem({required this.teamId, required this.name, this.logoUrl, this.isCaptain = false});
}

/// Los equipos del jugador en una fila de fichas con su escudo (la elegida, teñida de verde; el capitán, con una estrella).
/// Elegir una cambia el equipo activo de toda la app. Se desplaza hacia un lado si no caben.
class TeamSelectorRow extends StatelessWidget {
  static const double _chipHeight = 44;
  static const double _crestSize = 30;
  static const double _chipLeftPadding = 6;
  static const double _starSize = 14;

  final List<TeamSelectorItem> items;
  final String selectedTeamId;
  final ValueChanged<String> onSelected;

  const TeamSelectorRow({super.key, required this.items, required this.selectedTeamId, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0) const SizedBox(width: AppSpacing.sm),
            _TeamChip(item: items[index], isSelected: items[index].teamId == selectedTeamId, onTap: () => onSelected(items[index].teamId)),
          ],
        ],
      ),
    );
  }
}

class _TeamChip extends StatelessWidget {
  final TeamSelectorItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _TeamChip({required this.item, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: isSelected,
      label: item.isCaptain ? '${item.name}. ${LocaleKeys.mobile_teams_captain.tr()}' : item.name,
      child: ExcludeSemantics(
        child: Material(
          key: ValueKey('team-chip-${item.teamId}'),
          color: isSelected ? palette.actionSoft : palette.surface,
          shape: StadiumBorder(side: BorderSide(color: isSelected ? palette.action : palette.line2)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: isSelected ? null : onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: TeamSelectorRow._chipHeight),
              child: Padding(
                padding: const EdgeInsets.only(left: TeamSelectorRow._chipLeftPadding, right: AppSpacing.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TeamCrest(name: item.name, logoUrl: item.logoUrl, size: TeamSelectorRow._crestSize),
                    const SizedBox(width: AppSpacing.sm),
                    Text(item.name, style: AppTextStyles.secondary.copyWith(color: isSelected ? palette.actionInk : palette.ink2, fontWeight: FontWeight.w600)),
                    if (item.isCaptain) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Icon(Icons.star_rounded, size: TeamSelectorRow._starSize, color: palette.warnInk),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
