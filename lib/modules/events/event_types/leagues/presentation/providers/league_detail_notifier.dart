import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/events/event_types/leagues/domain/repositories/i_league_matches_repository.dart';
import 'package:sport_platform/modules/events/event_types/leagues/domain/repositories/i_league_teams_repository.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_access_error.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import '../../data/models/team_event_model.dart';

/// Los equipos y los partidos de un evento, solo para leerlos: los gestiona el organizador desde el panel.
class LeagueDetailNotifier extends ChangeNotifier {
  final ILeagueTeamsRepository _teamsRepo;
  final ILeagueMatchesRepository _matchesRepo;
  final String eventId;

  List<TeamEventModel> _teams = [];
  List<MatchModel> _matches = [];
  bool _loadingTeams = true;
  bool _loadingMatches = true;
  String? _teamsError;
  String? _matchesError;
  bool _isUnavailable = false;

  LeagueDetailNotifier({
    required ILeagueTeamsRepository teamsRepo,
    required ILeagueMatchesRepository matchesRepo,
    required this.eventId,
  })  : _teamsRepo = teamsRepo,
        _matchesRepo = matchesRepo;

  List<TeamEventModel> get teams => List.unmodifiable(_teams);
  List<MatchModel> get matches => List.unmodifiable(_matches);

  /// Cómo se llama cada equipo inscrito, por su id.
  Map<String, String> get teamNames => {for (final team in _teams) team.teamId: team.teamName};
  bool get loadingTeams => _loadingTeams;
  bool get loadingMatches => _loadingMatches;
  String? get teamsError => _teamsError;
  String? get matchesError => _matchesError;

  /// El backend dijo que el evento no está disponible por ahora (su organización tiene un inconveniente).
  bool get isUnavailable => _isUnavailable;

  void _markUnavailableIfRefused(Object error) {
    if (EventAccessError.fromException(error) == EventAccessError.eventUnavailable) _isUnavailable = true;
  }

  Future<void> loadTeams() async {
    _loadingTeams = true;
    _teamsError = null;
    notifyListeners();
    try {
      _teams = await _teamsRepo.getByEvent(eventId);
    } catch (error, stackTrace) {
      AppLogger.error('LeagueDetailNotifier.loadTeams', error, stackTrace);
      _markUnavailableIfRefused(error);
      _teamsError = LocaleKeys.leagues_error_load_teams;
    } finally {
      _loadingTeams = false;
      notifyListeners();
    }
  }

  Future<void> loadMatches() async {
    _loadingMatches = true;
    _matchesError = null;
    notifyListeners();
    try {
      _matches = await _matchesRepo.getByEvent(eventId);
    } catch (error, stackTrace) {
      AppLogger.error('LeagueDetailNotifier.loadMatches', error, stackTrace);
      _markUnavailableIfRefused(error);
      _matchesError = LocaleKeys.leagues_error_load_matches;
    } finally {
      _loadingMatches = false;
      notifyListeners();
    }
  }
}
