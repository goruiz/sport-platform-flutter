import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/datasource/standings_service.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/models/standing_model.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';
import 'package:sport_platform/shared/widgets/standings_table.dart';

/// La tabla de posiciones de un torneo sin fases: su encabezado queda fijo al desplazarse para no perder qué es cada
/// columna, y el equipo de quien mira va resaltado.
class StandingsTab extends StatefulWidget {
  static const int _skeletonRows = 6;
  static const double _skeletonRowHeight = 52;

  final String eventId;

  /// El equipo de quien mira; null si aún no tiene.
  final String? myTeamId;

  const StandingsTab({super.key, required this.eventId, this.myTeamId});

  @override
  State<StandingsTab> createState() => _StandingsTabState();
}

class _StandingsTabState extends State<StandingsTab> {
  late Future<List<StandingModel>> _standings;

  @override
  void initState() {
    super.initState();
    _standings = getIt<StandingsService>().getById(widget.eventId);
  }

  Future<void> _reload() async {
    setState(() => _standings = getIt<StandingsService>().getById(widget.eventId));
    await _standings.catchError((_) => <StandingModel>[]);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return FutureBuilder<List<StandingModel>>(
      future: _standings,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return _buildSkeleton();
        if (snapshot.hasError) return ErrorRetry(message: LocaleKeys.rankings_load_error.tr(), onRetry: _reload);
        final standings = snapshot.data ?? const <StandingModel>[];
        if (standings.isEmpty) {
          return EmptyState(
            icon: Icons.leaderboard_outlined,
            title: LocaleKeys.leagues_standings_empty.tr(),
            subtitle: LocaleKeys.leagues_standings_empty_subtitle.tr(),
          );
        }
        return _buildTable(standings);
      },
    );
  }

  Widget _buildTable(List<StandingModel> standings) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.compact)),
            child: const StandingsTableHeader(showGoalDifference: true),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: AppSpacing.listBottom),
                children: [for (final standing in standings) StandingsTableRowTile(row: _toRow(standing), isInZone: false, showGoalDifference: true)],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        for (var row = 0; row < StandingsTab._skeletonRows; row++) ...[
          const SkeletonBox(height: StandingsTab._skeletonRowHeight, radius: AppRadius.compact),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }

  StandingsTableRow _toRow(StandingModel standing) => StandingsTableRow(
        position: standing.position,
        teamName: standing.teamName,
        played: standing.played,
        won: standing.won,
        drawn: standing.drawn,
        lost: standing.lost,
        goalDifference: standing.goalDifference,
        points: standing.points,
        isMine: standing.teamId == widget.myTeamId,
      );
}
