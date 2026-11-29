import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/datasource/standings_service.dart';
import 'package:sport_platform/modules/home/domain/home_summaries.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/teams/data/datasource/teams_service.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';
import 'package:sport_platform/modules/events/shared/data/datasource/events_search_service.dart';
import 'package:sport_platform/modules/events/shared/data/datasource/team_events_service.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';
import 'package:sport_platform/modules/matches/data/datasource/matches_service.dart';
import 'package:sport_platform/modules/matches/domain/match_rules.dart';
import 'package:sport_platform/modules/teams/data/providers/active_team_notifier.dart';

/// Lo que muestra el inicio: los eventos y los partidos del equipo activo del usuario.
class HomeDashboardData {
  /// Los eventos en que juega el equipo activo; quien aún no tiene equipo ve los primeros que ordena el backend.
  final List<EventModel> events;

  /// Los partidos del equipo activo (vacío si aún no tiene equipo), no los de toda la plataforma ni los de sus otros equipos.
  final List<MatchModel> matches;
  final List<TeamModel> teams;

  /// El equipo cuya información se muestra: el que el jugador eligió ver; null si no tiene equipo.
  final String? activeTeamId;

  /// Dónde está el equipo activo en la tabla de [standingEvent]; null si no hay tabla o no se pudo leer (el resto del inicio
  /// no depende de ella).
  final TeamStandingSummary? standing;
  final EventModel? standingEvent;

  const HomeDashboardData({
    required this.events,
    required this.matches,
    required this.teams,
    this.activeTeamId,
    this.standing,
    this.standingEvent,
  });

  TeamModel? get currentTeam {
    final teamId = activeTeamId;
    if (teamId == null) return null;
    for (final team in teams) {
      if (team.id == teamId) return team;
    }
    return null;
  }

  /// El próximo evento: el que empieza antes entre los que no se cancelaron ni terminaron. Con un equipo activo solo
  /// cuentan los eventos en que juega ese equipo (si no tiene ninguno, no hay próximo evento: nunca se muestra uno de otro
  /// equipo); sin equipo, el que empieza antes de todos, y si el jugador tiene partidos, uno de sus eventos va primero.
  EventModel? nextEvent([DateTime? now]) {
    final clock = now ?? DateTime.now();
    final today = DateTime(clock.year, clock.month, clock.day);
    final upcoming = events.where((event) {
      final endDate = DateTime(event.endDate.year, event.endDate.month, event.endDate.day);
      return event.statusType != EventStatus.cancelled && !endDate.isBefore(today);
    }).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final myEventIds = {for (final match in matches) ?match.eventId};
    for (final event in upcoming) {
      if (myEventIds.contains(event.id)) return event;
    }
    if (_hasActiveTeam) return null;
    return upcoming.isEmpty ? null : upcoming.first;
  }

  bool get _hasActiveTeam => activeTeamId != null && activeTeamId!.isNotEmpty;

  /// El evento del que habla «Tu equipo en la liga»: el del próximo partido del equipo y, si no tiene, el de su último
  /// resultado.
  EventModel? featuredEvent([DateTime? now]) {
    final eventId = nextMatch(now)?.eventId ?? latestResult(now)?.eventId;
    if (eventId == null) return null;
    for (final event in events) {
      if (event.id == eventId) return event;
    }
    return null;
  }

  /// El próximo partido del equipo del usuario.
  MatchModel? nextMatch([DateTime? now]) {
    final upcoming = upcomingMatches(matches, now ?? DateTime.now());
    return upcoming.isEmpty ? null : upcoming.first;
  }

  /// El último resultado del equipo del usuario.
  MatchModel? latestResult([DateTime? now]) {
    final clock = now ?? DateTime.now();
    final played = playedMatches(matches)
        .where((match) => match.matchDate.isBefore(clock) && match.status != MatchStatus.cancelled)
        .toList();
    return played.isEmpty ? null : played.first;
  }

  /// El nombre de un equipo: el del propio equipo del usuario o el que el backend puso en sus partidos; un guion si
  /// el jugador no ve ese equipo.
  String teamName(String teamId) {
    for (final team in teams) {
      if (team.id == teamId) return team.name;
    }
    for (final match in matches) {
      if (match.homeTeamId == teamId && match.homeTeamName != null) return match.homeTeamName!;
      if (match.awayTeamId == teamId && match.awayTeamName != null) return match.awayTeamName!;
    }
    return '—';
  }

  String eventName(String? eventId) {
    if (eventId == null) return '';
    for (final event in events) {
      if (event.id == eventId) return event.name;
    }
    for (final match in matches) {
      if (match.eventId == eventId && match.eventName != null) return match.eventName!;
    }
    return '';
  }
}

class HomeDashboardService {
  final EventsSearchService _eventsSearchService = getIt<EventsSearchService>();
  final MatchesService _matchesService = getIt<MatchesService>();
  final TeamsService _teamsService = getIt<TeamsService>();
  final PlayersService _playersService = getIt<PlayersService>();
  final TeamEventsService _teamEventsService = getIt<TeamEventsService>();
  final ActiveTeamNotifier _activeTeam = getIt<ActiveTeamNotifier>();

  Future<HomeDashboardData> load() async {
    await UserSession.loadFromStorage();
    // Solo lo que el inicio muestra: los partidos y el jugador del usuario, y de ahí su equipo y sus eventos; no todos los
    // eventos ni todos los equipos que la app puede ver.
    final responses = await Future.wait<dynamic>([
      _matchesService.getMine(),
      _playersService.getCurrent(),
    ]);
    final allMatches = responses[0] as List<MatchModel>;
    final activeTeamId = (await _activeTeam.sync(responses[1] as PlayerModel?))?.teamId;
    final eventsAndTeam = await Future.wait<dynamic>([
      _readEvents(allMatches, activeTeamId),
      _readTeam(activeTeamId),
    ]);

    final data = HomeDashboardData(
      events: eventsAndTeam[0] as List<EventModel>,
      // `getMine` trae los partidos de todos sus equipos: el inicio muestra solo los del equipo activo.
      matches: matchesOfTeam(allMatches, activeTeamId),
      teams: eventsAndTeam[1] as List<TeamModel>,
      activeTeamId: activeTeamId,
    );
    return _withStanding(data);
  }

  /// Agrega dónde está el equipo en la tabla de su evento. Es un adorno del inicio: si falla, se sigue sin él.
  Future<HomeDashboardData> _withStanding(HomeDashboardData data) async {
    final teamId = data.activeTeamId;
    final event = data.featuredEvent();
    if (teamId == null || event == null) return data;
    try {
      final standings = await getIt<StandingsService>().getById(event.id);
      return HomeDashboardData(
        events: data.events,
        matches: data.matches,
        teams: data.teams,
        activeTeamId: teamId,
        standing: summarizeStanding(standings, teamId),
        standingEvent: event,
      );
    } catch (error) {
      AppLogger.warning('HomeDashboardService._withStanding', error);
      return data;
    }
  }

  /// Los eventos en que juega el equipo activo (los de sus partidos, que ya se leyeron); sin equipo, la primera página
  /// que ordena el backend (lo que está en curso va primero).
  Future<List<EventModel>> _readEvents(List<MatchModel> allMatches, String? activeTeamId) async {
    if (activeTeamId == null || activeTeamId.isEmpty) return (await _eventsSearchService.search()).events;
    return _teamEventsService.getOfMatches(allMatches, activeTeamId);
  }

  Future<List<TeamModel>> _readTeam(String? teamId) async {
    if (teamId == null || teamId.isEmpty) return const [];
    final team = await _teamsService.getById(teamId);
    return team == null ? const [] : [team];
  }
}
