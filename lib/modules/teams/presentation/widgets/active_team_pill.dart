import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/modules/teams/data/providers/active_team_notifier.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';
import 'package:sport_platform/shared/widgets/team_chip.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// Dice de qué equipo es lo que se ve en la pantalla y deja cambiarlo sin salir de ella. Va en las pantallas que dependen
/// del equipo activo (inicio, partidos, reportes, rankings); quien tiene un solo equipo no tiene nada que cambiar y no ve
/// nada.
class ActiveTeamPill extends StatelessWidget {
  /// Separación alrededor; solo se aplica cuando se dibuja, para que no deje un hueco en quien no lo ve.
  final EdgeInsetsGeometry margin;

  /// Solo para las pruebas; la app usa el de [getIt].
  final ActiveTeamNotifier? notifier;

  /// Sobre una cabecera verde (Inicio) el chip se pinta con el velo claro de la cabecera.
  final bool onHero;

  const ActiveTeamPill({super.key, this.margin = EdgeInsets.zero, this.notifier, this.onHero = false});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final source = notifier ?? getIt<ActiveTeamNotifier>();
    return ListenableBuilder(
      listenable: source,
      builder: (context, _) {
        final team = source.activeTeam;
        if (!source.hasSeveralTeams || team == null) return const SizedBox.shrink();
        return Padding(
          padding: margin,
          child: Align(
            alignment: Alignment.centerLeft,
            child: TeamChip(
              teamName: team.teamName,
              onHero: onHero,
              onTap: () => showTeamPickerSheet(context, source),
              semanticLabel: '${LocaleKeys.mobile_teams_active_team_label.tr()}: ${team.teamName}',
            ),
          ),
        );
      },
    );
  }
}

/// Abre la hoja con los equipos del jugador; al elegir uno pasa a ser el activo de toda la app y la hoja se cierra.
Future<void> showTeamPickerSheet(BuildContext context, ActiveTeamNotifier notifier) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => _TeamPickerSheet(notifier: notifier),
  );
}

class _TeamPickerSheet extends StatelessWidget {
  final ActiveTeamNotifier notifier;

  const _TeamPickerSheet({required this.notifier});

  @override
  Widget build(BuildContext context) {
    context.locale;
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
              child: Text(
                LocaleKeys.mobile_teams_switch_title.tr(),
                style: AppTextStyles.sectionTitle.copyWith(color: context.palette.ink, fontSize: 21),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: notifier.teams.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) => _TeamOption(
                  team: notifier.teams[index],
                  isActive: notifier.teams[index].teamId == notifier.activeTeamId,
                  onTap: () {
                    notifier.select(notifier.teams[index].teamId);
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un equipo de la hoja: su escudo, su nombre y, si es el capitán, lo dice; el activo va marcado.
class _TeamOption extends StatelessWidget {
  final PlayerTeam team;
  final bool isActive;
  final VoidCallback onTap;

  const _TeamOption({required this.team, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: isActive,
      child: Material(
        key: ValueKey('team-option-${team.teamId}'),
        color: isActive ? palette.actionSoft : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.option),
          side: BorderSide(color: isActive ? palette.action : palette.line),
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
                  TeamCrest(name: team.teamName, size: AppSizes.touchTarget - AppSpacing.sm),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(team.teamName, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                        if (team.isCaptain)
                          Text(LocaleKeys.mobile_teams_captain.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
                      ],
                    ),
                  ),
                  if (isActive) Icon(Icons.check_circle, color: palette.actionInk),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
