import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/teams/data/datasource/team_stats_service.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_stats_model.dart';

/// El estado del historial de partidos de un equipo, paginado por el servidor (el más reciente primero).
class TeamMatchesNotifier extends ChangeNotifier {
  /// Filas por página: el historial de un equipo crece sin límite, y diez caben sin desplazar demasiado en el teléfono.
  static const int pageSize = 10;

  final String teamId;
  final TeamStatsService _service;

  TeamMatchesNotifier({required this.teamId, TeamStatsService? service}) : _service = service ?? TeamStatsService();

  PageResult<TeamMatchHistoryModel>? _page;
  int _pageIndex = 0;
  bool _isLoading = true;
  String? _errorKey;

  // Cuenta las lecturas pedidas: una respuesta lenta de una página que ya se dejó no pisa a la más nueva.
  int _requestCount = 0;

  PageResult<TeamMatchHistoryModel>? get page => _page;
  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;

  /// Hay una página en pantalla y se está pidiendo otra: la barra se atenúa en vez de volver a los bloques grises.
  bool get isChangingPage => _isLoading && _page != null;

  Future<void> load() => _read(_pageIndex);

  Future<void> goToNext() => _read(_pageIndex + 1);

  Future<void> goToPrevious() => _read(_pageIndex - 1);

  Future<void> _read(int pageIndex) async {
    final request = ++_requestCount;
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      final result = await _service.getMatches(teamId, page: pageIndex, size: pageSize);
      if (request != _requestCount) return;
      _page = result;
      _pageIndex = pageIndex;
    } catch (error, stackTrace) {
      AppLogger.error('TeamMatchesNotifier._read', error, stackTrace);
      if (request != _requestCount) return;
      _errorKey = LocaleKeys.admin_teams_stats_errors_matches;
    } finally {
      if (request == _requestCount) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }
}
