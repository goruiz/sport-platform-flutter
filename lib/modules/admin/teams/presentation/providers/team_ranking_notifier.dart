import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/teams/data/datasource/team_stats_service.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_stats_model.dart';
import 'package:sport_platform/modules/admin/teams/domain/player_ranking_rules.dart';

/// El estado del ranking de jugadores de un equipo: la métrica por la que se ordena y los jugadores marcados para compararse.
class TeamRankingNotifier extends ChangeNotifier {
  final String teamId;
  final TeamStatsService _service;

  TeamRankingNotifier({required this.teamId, TeamStatsService? service}) : _service = service ?? TeamStatsService();

  List<TeamPlayerStatsModel> _players = const [];
  TeamPlayerMetric _metric = TeamPlayerMetric.goals;
  List<String> _comparedIds = const [];
  bool _isLoading = true;
  String? _errorKey;

  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;
  TeamPlayerMetric get metric => _metric;
  List<String> get comparedIds => _comparedIds;
  bool get hasPlayers => _players.isNotEmpty;
  bool get canCompareMore => canAddComparedPlayer(_comparedIds);
  List<RankedTeamPlayer> get ranking => rankTeamPlayers(_players, _metric);

  /// Los jugadores marcados, en el orden en que se marcaron.
  List<TeamPlayerStatsModel> get comparedPlayers => [
        for (final id in _comparedIds) ..._players.where((player) => player.playerId == id),
      ];

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      _players = await _service.getPlayers(teamId);
      _comparedIds = keepExistingComparedPlayers(_comparedIds, _players);
    } catch (error, stackTrace) {
      AppLogger.error('TeamRankingNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_teams_stats_errors_players;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void sortBy(TeamPlayerMetric metric) {
    _metric = metric;
    notifyListeners();
  }

  void toggleCompared(String playerId) {
    _comparedIds = toggleComparedPlayer(_comparedIds, playerId);
    notifyListeners();
  }

  void clearComparison() {
    _comparedIds = const [];
    notifyListeners();
  }
}
