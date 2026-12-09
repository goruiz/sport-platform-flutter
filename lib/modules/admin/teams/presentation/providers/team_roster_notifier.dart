import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/teams/data/datasource/team_roster_service.dart';
import 'package:sport_platform/modules/admin/teams/domain/roster_rules.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_status.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// El estado de la plantilla de un equipo: sus jugadores, el filtro por estado y los cambios que hace el administrador
/// (capitán, administrador del equipo, activo o inactivo, sacar del equipo). Se crea en el `State` de la página.
///
/// Cada cambio, si el backend lo acepta, vuelve a leer la lista: el backend pudo mover más que a ese jugador (un capitán
/// nuevo hace que el anterior ceda el puesto). Uno que el backend rechaza lanza su error y deja la lista como estaba.
class TeamRosterNotifier extends ChangeNotifier {
  final TeamModel team;
  final TeamRosterService _service;

  TeamRosterNotifier({required this.team, TeamRosterService? service}) : _service = service ?? TeamRosterService();

  List<RosterRow> _rows = const [];
  TeamPlayerStatus? _statusFilter;
  bool _isLoading = true;
  String? _errorKey;
  String? _changingPlayerId;

  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;
  TeamPlayerStatus? get statusFilter => _statusFilter;
  List<RosterRow> get allRows => _rows;
  RosterStatusCounts get counts => countRosterByStatus(_rows);
  List<RosterRow> get visibleRows => filterRosterByStatus(_rows, _statusFilter);

  /// El jugador al que se le está haciendo un cambio; mientras tanto no se acepta otro.
  String? get changingPlayerId => _changingPlayerId;
  bool get isChanging => _changingPlayerId != null;

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    await _readRoster();
    _isLoading = false;
    notifyListeners();
  }

  /// Vuelve a leer la plantilla sin tapar la lista con el cargando (tras un cambio o una invitación).
  Future<void> reload() async {
    await _readRoster();
    notifyListeners();
  }

  Future<void> _readRoster() async {
    try {
      final players = await _service.getByTeam(team.id);
      _rows = buildRoster(players, team.id);
      _errorKey = null;
      _dropFilterWithoutPlayers();
    } catch (error, stackTrace) {
      AppLogger.error('TeamRosterNotifier._readRoster', error, stackTrace);
      _errorKey = LocaleKeys.admin_teams_players_load_error;
    }
  }

  /// Si el estado elegido se queda sin jugadores (se activó al último inactivo), vuelve a «Todos» para siempre en vez de
  /// reaparecer solo cuando otro pase a ese estado y esconder al resto.
  void _dropFilterWithoutPlayers() {
    final filter = _statusFilter;
    if (filter != null && counts.of(filter) == 0) _statusFilter = null;
  }

  void filterByStatus(TeamPlayerStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  Future<void> toggleCaptain(RosterRow row) =>
      _change(row, () => _service.setCaptain(row.player.id, isCaptain: !row.isCaptain, teamId: team.id));

  Future<void> toggleTeamAdmin(RosterRow row) =>
      _change(row, () => _service.setTeamAdmin(row.player.id, isTeamAdmin: !row.isTeamAdmin, teamId: team.id));

  Future<void> toggleStatus(RosterRow row) =>
      _change(row, () => _service.updateStatus(row.player.id, TeamPlayerStatus.flipped(row.status).apiValue));

  Future<void> removeFromTeam(RosterRow row) => _change(row, () => _service.removeFromTeam(row.player.id, team.id));

  Future<void> _change(RosterRow row, Future<void> Function() request) async {
    if (isChanging) return;
    _changingPlayerId = row.player.id;
    notifyListeners();
    try {
      await request();
      await _readRoster();
    } finally {
      _changingPlayerId = null;
      notifyListeners();
    }
  }
}
