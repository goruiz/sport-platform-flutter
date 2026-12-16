import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/models/team_event_model.dart';
import 'package:sport_platform/modules/events/event_types/leagues/domain/repositories/i_league_matches_repository.dart';
import 'package:sport_platform/modules/events/event_types/leagues/domain/repositories/i_league_teams_repository.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/enums/league_detail_tab.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/pages/team_in_event_page.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/providers/league_detail_notifier.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/widgets/league_header.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/widgets/league_matches_tab.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/widgets/league_summary_tab.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/widgets/standings_tab.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_access_error.dart';
import 'package:sport_platform/modules/events/shared/presentation/widgets/championship_tab.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_list_view.dart';
import 'package:sport_platform/modules/matches/presentation/pages/match_detail_page.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/rankings/presentation/widgets/event_leaders_tab.dart';
import 'package:sport_platform/modules/teams/data/providers/active_team_notifier.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/underline_tabs.dart';

/// El detalle de un torneo para el jugador, con la misma cabecera y pestañas sea cual sea su formato: Resumen, Partidos,
/// Posiciones (la tabla o, si el formato tiene fases, el campeonato) y Líderes. Solo se lee: el organizador lo gestiona
/// desde el panel.
class LeagueDetailPage extends StatefulWidget {
  final EventModel event;
  final LeagueDetailTab initialTab;

  const LeagueDetailPage({super.key, required this.event, this.initialTab = LeagueDetailTab.summary});

  @override
  State<LeagueDetailPage> createState() => _LeagueDetailPageState();
}

class _LeagueDetailPageState extends State<LeagueDetailPage> {
  /// Cuántos partidos próximos caben en el resumen.
  static const int _summaryMatchesLimit = 2;

  late final LeagueDetailNotifier _notifier;
  late LeagueDetailTab _tab = widget.initialTab;

  /// Las pestañas que ya se abrieron: cada una se construye (y lee sus datos) la primera vez que se entra y luego se
  /// conserva, así abrir el torneo no pide la tabla y los líderes si nadie los mira.
  final Set<LeagueDetailTab> _openedTabs = {};

  /// El equipo activo y el jugador de la cuenta: resaltan lo propio en la tabla y en los líderes. Sin ellos solo se omite eso.
  String? _myTeamId;
  String? _myPlayerId;

  EventModel get _event => widget.event;

  /// El evento no se puede ver por ahora: la lista ya lo avisó o el backend acaba de negarlo.
  bool get _isUnavailable => _event.isUnavailable || _notifier.isUnavailable;

  @override
  void initState() {
    super.initState();
    _openedTabs.add(_tab);
    _notifier = LeagueDetailNotifier(
      teamsRepo: getIt<ILeagueTeamsRepository>(),
      matchesRepo: getIt<ILeagueMatchesRepository>(),
      eventId: _event.id,
    )
      ..loadTeams()
      ..loadMatches();
    _myTeamId = getIt.isRegistered<ActiveTeamNotifier>() ? getIt<ActiveTeamNotifier>().activeTeamId : null;
    _readCurrentPlayer();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  Future<void> _readCurrentPlayer() async {
    if (!getIt.isRegistered<PlayersService>()) return;
    try {
      final player = await getIt<PlayersService>().getCurrent();
      if (mounted) setState(() => _myPlayerId = player?.id);
    } catch (error) {
      AppLogger.warning('_LeagueDetailPageState._readCurrentPlayer', error);
    }
  }

  void _selectTab(LeagueDetailTab tab) => setState(() {
        _tab = tab;
        _openedTabs.add(tab);
      });

  /// El detalle de un equipo del evento: su balance, sus partidos, sus goleadores y, si se ve, su plantilla.
  void _openTeam(TeamEventModel team) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TeamInEventPage(event: _event, team: team, teamNames: _notifier.teamNames)),
    );
  }

  /// El detalle del partido: su cronología de goles y tarjetas (la registra el organizador en el panel).
  void _openMatch(MatchModel match) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MatchDetailPage(match: match, homeName: _teamName(match.homeTeamId), awayName: _teamName(match.awayTeamId), eventName: _event.name),
      ),
    );
  }

  String _teamName(String teamId) => _notifier.teamNames[teamId] ?? '—';

  /// Los primeros partidos por jugar (o el que está en vivo) para el resumen.
  List<MatchModel> _nextMatches() {
    final view = buildMatchListView(_notifier.matches, MatchListFilter.upcoming, DateTime.now());
    return [...view.live, for (final group in view.groups) ...group.matches].take(_summaryMatchesLimit).toList();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LeagueHeader(event: _event),
            if (_isUnavailable)
              Expanded(child: _buildUnavailableNotice())
            else ...[
              UnderlineTabs(
                labels: [for (final tab in LeagueDetailTab.values) tab.translationKey.tr()],
                selectedIndex: _tab.index,
                onChanged: (index) => _selectTab(LeagueDetailTab.values[index]),
              ),
              Expanded(
                child: IndexedStack(
                  index: _tab.index,
                  children: [for (final tab in LeagueDetailTab.values) _openedTabs.contains(tab) ? _buildTab(tab) : const SizedBox.shrink()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Lo único que ve el jugador de un evento no disponible: sin pestañas ni datos, y sin hablar de planes o pagos.
  Widget _buildUnavailableNotice() => EmptyState(
        icon: Icons.lock_clock_outlined,
        title: LocaleKeys.event_unavailable_title.tr(),
        subtitle: EventAccessError.eventUnavailable.translationKey.tr(),
      );

  Widget _buildTab(LeagueDetailTab tab) => switch (tab) {
        LeagueDetailTab.summary => _buildSummaryTab(),
        LeagueDetailTab.matches => _buildMatchesTab(),
        LeagueDetailTab.standings => _buildStandingsTab(),
        LeagueDetailTab.leaders => EventLeadersTab(eventId: _event.id, myPlayerId: _myPlayerId, myTeamId: _myTeamId),
      };

  Widget _buildSummaryTab() {
    return LeagueSummaryTab(
      event: _event,
      nextMatches: _nextMatches(),
      teams: _notifier.teams,
      isLoading: _notifier.loadingMatches,
      hasError: _notifier.matchesError != null,
      onRetry: _notifier.loadMatches,
      myTeamId: _myTeamId,
      homeNameOf: (match) => _teamName(match.homeTeamId),
      awayNameOf: (match) => _teamName(match.awayTeamId),
      onSeeMatches: () => _selectTab(LeagueDetailTab.matches),
      onOpenMatch: _openMatch,
      onOpenTeam: _openTeam,
    );
  }

  Widget _buildMatchesTab() {
    return LeagueMatchesTab(
      matches: _notifier.matches,
      isLoading: _notifier.loadingMatches,
      error: _notifier.matchesError?.tr(),
      onRetry: _notifier.loadMatches,
      myTeamId: _myTeamId,
      homeNameOf: (match) => _teamName(match.homeTeamId),
      awayNameOf: (match) => _teamName(match.awayTeamId),
      onOpen: _openMatch,
    );
  }

  /// Un evento con formato muestra su campeonato (etapas, tablas y llave); uno sin formato, la tabla de posiciones.
  Widget _buildStandingsTab() {
    return _event.hasChampionship
        ? ChampionshipTab(eventId: _event.id, myTeamId: _myTeamId)
        : StandingsTab(eventId: _event.id, myTeamId: _myTeamId);
  }
}
