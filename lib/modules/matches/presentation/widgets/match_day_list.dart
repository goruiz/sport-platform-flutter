import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_day_groups.dart';
import 'package:sport_platform/modules/matches/domain/match_list_view.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_row.dart';

/// Los partidos de una lista (Partidos, el detalle de un torneo): los que están en vivo arriba y el resto en bloques por
/// día, con el día una sola vez en el encabezado de su bloque. Se puede refrescar tirando hacia abajo.
class MatchDayList extends StatelessWidget {
  final MatchListView view;
  final String Function(MatchModel match) homeNameOf;
  final String Function(MatchModel match) awayNameOf;

  /// El equipo del jugador: sus partidos dicen cómo le fue.
  final String? myTeamId;
  final void Function(MatchModel match) onOpen;
  final Future<void> Function() onRefresh;

  const MatchDayList({
    super.key,
    required this.view,
    required this.homeNameOf,
    required this.awayNameOf,
    required this.myTeamId,
    required this.onOpen,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xs, AppSpacing.page, AppSpacing.listBottom),
        children: [
          if (view.live.isNotEmpty) ..._buildSection(LocaleKeys.leagues_match_status_in_progress.tr(), view.live),
          for (final group in view.groups) ..._buildDayGroup(context, group),
        ],
      ),
    );
  }

  /// Un día con sus partidos: el día va una sola vez, en el encabezado, y no en cada fila.
  List<Widget> _buildDayGroup(BuildContext context, MatchDayGroup group) {
    final label = DateFormatters.friendlyDay(group.day, context.locale.languageCode);
    return _buildSection(toBeginningOfSentenceCase(label) ?? label, group.matches);
  }

  List<Widget> _buildSection(String title, List<MatchModel> matches) {
    return [
      _DayHeader(title: title),
      for (final match in matches) ...[
        MatchRow(
          match: match,
          homeName: homeNameOf(match),
          awayName: awayNameOf(match),
          myTeamId: myTeamId,
          onTap: () => onOpen(match),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    ];
  }
}

/// El encabezado de cada bloque de la lista: «En vivo», «Hoy», «Mañana» o «mié, 12 nov».
class _DayHeader extends StatelessWidget {
  final String title;

  const _DayHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.md, 0, AppSpacing.sm),
      child: Semantics(
        header: true,
        child: Text(title, style: AppTextStyles.sectionTitle.copyWith(color: context.palette.ink, fontSize: 15)),
      ),
    );
  }
}
