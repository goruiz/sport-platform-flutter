import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/teams/data/datasource/team_stats_service.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_stats_model.dart';

/// El estado de la pestaña «Resumen» de las estadísticas de un equipo: sus totales. Se lee al abrir la pestaña.
class TeamSummaryNotifier extends ChangeNotifier {
  final String teamId;
  final TeamStatsService _service;

  TeamSummaryNotifier({required this.teamId, TeamStatsService? service}) : _service = service ?? TeamStatsService();

  TeamStatsModel? _stats;
  bool _isLoading = true;
  String? _errorKey;

  TeamStatsModel? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      _stats = await _service.getStats(teamId);
    } catch (error, stackTrace) {
      AppLogger.error('TeamSummaryNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_teams_stats_errors_load;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
