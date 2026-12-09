import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/teams/data/datasource/team_roster_service.dart';
import 'package:sport_platform/modules/admin/teams/domain/roster_rules.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// En qué va la búsqueda de una persona por su correo.
enum InviteLookupStatus {
  /// Nada buscado todavía, o el correo se editó desde la última búsqueda.
  idle,
  found,

  /// No hay ningún jugador registrado con ese correo: se le puede invitar a registrarse.
  notFound,
  failed,
}

/// El estado de la hoja «Agregar jugador»: busca por correo exacto y envía la invitación que corresponda. **Nadie entra a un
/// equipo por decisión del administrador**: a un jugador registrado le llega una invitación que acepta en la app (y al
/// aceptarla deja el equipo que tuviera en esa organización); a un correo desconocido se le manda el enlace de registro.
class TeamInviteNotifier extends ChangeNotifier {
  final TeamModel team;
  final TeamRosterService _service;

  TeamInviteNotifier({required this.team, TeamRosterService? service}) : _service = service ?? TeamRosterService();

  InviteLookupStatus _status = InviteLookupStatus.idle;
  String _searchedEmail = '';
  PlayerModel? _player;
  bool _isSearching = false;
  bool _isSubmitting = false;
  String? _lookupErrorKey;

  InviteLookupStatus get status => _status;

  /// El correo que se buscó, aunque el campo diga otro ahora.
  String get searchedEmail => _searchedEmail;
  PlayerModel? get player => _player;
  bool get isSearching => _isSearching;
  bool get isSubmitting => _isSubmitting;
  String? get lookupErrorKey => _lookupErrorKey;

  /// Qué le pasaría al jugador encontrado si acepta; null mientras no hay uno.
  TeamPlayerMembership? get membership => _player == null ? null : membershipOf(_player!, team);

  /// El equipo que la invitación reemplazaría: el que el jugador ya tiene en la organización de este.
  String get teamToReplaceName {
    final player = _player;
    if (player == null) return '';
    return findTeamInSameOrganization(player, team)?.teamName ?? player.teamName ?? '';
  }

  /// Los equipos que el jugador tiene en otras organizaciones (si quien mira los ve): se quedan como están.
  String get otherOrganizationTeamNames {
    final player = _player;
    if (player == null) return '';
    return listTeamsInOtherOrganizations(player, team).map((playerTeam) => playerTeam.teamName).join(', ');
  }

  /// Editar el correo deja viejo el resultado anterior: se borra en vez de quedar junto a otro correo.
  void emailEdited() {
    if (_status == InviteLookupStatus.idle) return;
    _status = InviteLookupStatus.idle;
    _player = null;
    _lookupErrorKey = null;
    notifyListeners();
  }

  Future<void> search(String email) async {
    final normalized = email.trim();
    _isSearching = true;
    notifyListeners();
    try {
      final player = await _service.findByEmail(normalized);
      _searchedEmail = normalized;
      _player = player;
      _lookupErrorKey = null;
      _status = player == null ? InviteLookupStatus.notFound : InviteLookupStatus.found;
    } catch (error, stackTrace) {
      AppLogger.error('TeamInviteNotifier.search', error, stackTrace);
      _searchedEmail = normalized;
      _player = null;
      _status = InviteLookupStatus.failed;
      _lookupErrorKey = LocaleKeys.admin_teams_players_add_errors_search;
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Invita al jugador encontrado: le llega un correo y entra al equipo solo si acepta la invitación en la app. Lanza el
  /// error de la petición para que la hoja lo explique.
  Future<void> inviteFoundPlayer() async {
    final player = _player;
    if (player == null) return;
    await _submit(() => _service.inviteRegisteredPlayer(email: player.email, teamId: team.id));
  }

  /// Envía el enlace de registro a un correo que no existe; la persona entra al equipo al registrarse.
  Future<void> inviteUnregisteredEmail() => _submit(() => _service.inviteToRegister(email: _searchedEmail, teamId: team.id));

  Future<void> _submit(Future<void> Function() request) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      await request();
      _startNewSearch();
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Deja la hoja lista para el siguiente jugador.
  void _startNewSearch() {
    _status = InviteLookupStatus.idle;
    _player = null;
    _lookupErrorKey = null;
  }
}
