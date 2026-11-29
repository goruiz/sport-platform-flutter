import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/models/team_event_model.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';

/// Los equipos inscritos en un torneo: cada uno con su escudo y su nombre (hasta dos líneas), en una cuadrícula de tarjeta.
/// Tocar un equipo abre su detalle en el torneo.
class LeagueTeamsGrid extends StatelessWidget {
  static const int _columns = 4;
  static const double _crestSize = 40;

  final List<TeamEventModel> teams;
  final void Function(TeamEventModel team) onOpen;

  const LeagueTeamsGrid({super.key, required this.teams, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tileWidth = (constraints.maxWidth - AppSpacing.xs * (_columns - 1)) / _columns;
          return Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.md,
            children: [for (final team in teams) SizedBox(width: tileWidth, child: _TeamTile(team: team, onTap: () => onOpen(team)))],
          );
        },
      ),
    );
  }
}

class _TeamTile extends StatelessWidget {
  final TeamEventModel team;
  final VoidCallback onTap;

  const _TeamTile({required this.team, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: team.teamName,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.compact),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                children: [
                  TeamCrest(name: team.teamName, size: LeagueTeamsGrid._crestSize),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    team.teamName,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(color: context.palette.ink2, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
